-- Places a curator picked as hot or new. New users see them first in the deck; the app never shows the mark.
create table catalog_highlight
(
    restaurant_id uuid                     not null primary key references catalog_restaurant (id) on delete cascade,
    kind          text                     not null check (kind in ('hot', 'new')),
    created_at    timestamp with time zone not null default now()
);

alter table catalog_highlight enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table catalog_highlight from %I', api_role);
                end if;
            end loop;
    end
$$;
