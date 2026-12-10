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

alter table event_publication enable row level security;
alter table event_publication_archive enable row level security;

create function outbox_maintain_archive(retention interval) returns int
    language plpgsql
    set search_path = ''
    set lock_timeout = '5s'
as
$$
declare
    month_start    date;
    partition_name text;
    old_partition  record;
    dropped        int := 0;
begin
    perform pg_advisory_xact_lock(hashtext('outbox_maintain_archive'));

    for i in -1..2
        loop
            month_start := (date_trunc('month', now()) + make_interval(months => i))::date;
            partition_name := 'event_publication_archive_' || to_char(month_start, 'YYYY_MM');
            if to_regclass('public.' || quote_ident(partition_name)) is null then
                execute format(
                        'create table public.%I partition of public.event_publication_archive for values from (%L) to (%L)',
                        partition_name,
                        month_start,
                        (month_start + interval '1 month')::date
                        );
                execute format('alter table public.%I enable row level security', partition_name);
            end if;
        end loop;

    for old_partition in
        select child.relname as name
        from pg_catalog.pg_inherits
                 join pg_catalog.pg_class child on child.oid = pg_inherits.inhrelid
        where pg_inherits.inhparent = 'public.event_publication_archive'::regclass
          and child.relname ~ '^event_publication_archive_\d{4}_\d{2}$'
          and to_date(right(child.relname, 7), 'YYYY_MM') + interval '1 month' < now() - retention
        loop
            execute format('drop table public.%I', old_partition.name);
            dropped := dropped + 1;
        end loop;

    return dropped;
end;
$$;

revoke execute on function outbox_maintain_archive(interval) from public;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on function outbox_maintain_archive(interval) from %I', api_role);
                    execute format('revoke all on table event_publication, event_publication_archive from %I', api_role);
                end if;
            end loop;
    end
$$;

select outbox_maintain_archive(interval '30 days');
