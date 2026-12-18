-- Which source photo each stored photo was copied from, so a re-import copies only new or changed photos.
create table catalog_photo_copy
(
    key        text                     not null primary key,
    source_url text                     not null,
    stored_url text                     not null,
    copied_at  timestamp with time zone not null default now()
);

alter table catalog_photo_copy enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table catalog_photo_copy from %I', api_role);
                end if;
            end loop;
    end
$$;
