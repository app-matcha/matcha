create table ingestion_place
(
    source          text                     not null,
    external_id     text                     not null,
    record          jsonb                    not null,
    place           jsonb                    not null,
    scraped_at      timestamp with time zone,
    first_seen_at   timestamp with time zone not null default now(),
    last_seen_at    timestamp with time zone not null default now(),
    last_changed_at timestamp with time zone not null default now(),
    primary key (source, external_id)
);

create table ingestion_run
(
    id          uuid                     not null primary key,
    source      text                     not null,
    input       text                     not null,
    started_at  timestamp with time zone not null default now(),
    finished_at timestamp with time zone,
    report      jsonb
);

alter table ingestion_place enable row level security;
alter table ingestion_run enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table ingestion_place, ingestion_run from %I', api_role);
                end if;
            end loop;
    end
$$;
