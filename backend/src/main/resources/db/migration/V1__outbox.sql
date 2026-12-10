-- Transactional outbox (ADR-0004), using Spring Modulith's event publication
-- registry (JDBC schema v2). The backend owns this schema through Flyway, so
-- Modulith's own schema initialisation is turned off.
--
-- event_publication holds unpublished events only: with completion-mode
-- "archive" Modulith moves an event to event_publication_archive once Kafka
-- acknowledges it. The archive is partitioned by month on completion_date and
-- old partitions are dropped by outbox_maintain_archive().

create table event_publication
(
    id                     uuid                     not null primary key,
    listener_id            text                     not null,
    event_type             text                     not null,
    serialized_event       text                     not null,
    publication_date       timestamp with time zone not null,
    completion_date        timestamp with time zone,
    status                 text,
    completion_attempts    int,
    last_resubmission_date timestamp with time zone
);

create index event_publication_serialized_event_hash_idx on event_publication using hash (serialized_event);
create index event_publication_by_publication_date_idx on event_publication (publication_date);

create table event_publication_archive
(
    id                     uuid                     not null,
    listener_id            text                     not null,
    event_type             text                     not null,
    serialized_event       text                     not null,
    publication_date       timestamp with time zone not null,
    completion_date        timestamp with time zone not null,
    status                 text,
    completion_attempts    int,
    last_resubmission_date timestamp with time zone,
    primary key (id, completion_date)
) partition by range (completion_date);

-- Supabase exposes the public schema through its Data API. Only the backend
-- reads these tables, so row level security with no policies shuts out the
-- anon and authenticated roles (ADR-0007).
alter table event_publication enable row level security;
alter table event_publication_archive enable row level security;

-- Creates the archive partitions for last month, this month and the next two,
-- and drops partitions whose newest possible row is older than the retention.
-- Safe to run from several processes at once. Returns the number dropped.
create function outbox_maintain_archive(retention interval) returns int
    language plpgsql
as
$$
declare
    month_start    date;
    partition_name text;
    partition   record;
    dropped     int := 0;
begin
    perform pg_advisory_xact_lock(hashtext('outbox_maintain_archive'));

    for i in -1..2
        loop
            month_start := (date_trunc('month', now()) + make_interval(months => i))::date;
            partition_name := 'event_publication_archive_' || to_char(month_start, 'YYYY_MM');
            execute format(
                    'create table if not exists %I partition of event_publication_archive for values from (%L) to (%L)',
                    partition_name,
                    month_start,
                    (month_start + interval '1 month')::date
                    );
            execute format('alter table %I enable row level security', partition_name);
        end loop;

    for partition in
        select child.relname as name
        from pg_inherits
                 join pg_class parent on parent.oid = pg_inherits.inhparent
                 join pg_class child on child.oid = pg_inherits.inhrelid
        where parent.relname = 'event_publication_archive'
          and child.relname ~ '^event_publication_archive_\d{4}_\d{2}$'
          and to_date(right(child.relname, 7), 'YYYY_MM') + interval '1 month' < now() - retention
        loop
            execute format('drop table %I', partition.name);
            dropped := dropped + 1;
        end loop;

    return dropped;
end;
$$;

select outbox_maintain_archive(interval '30 days');
