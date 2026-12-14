alter table catalog_restaurant
    add column booking_provider text,
    add column price_range      text check (price_range ~ '^€\d+(–\d+|\+)$'),
    add column menu_url         text check (menu_url ~ '^https?://');

update catalog_restaurant
set booking_provider = 'TheFork'
where booking_url is not null;

alter table catalog_restaurant
    add constraint catalog_restaurant_booking_provider_check check ((booking_url is null) = (booking_provider is null));

create table catalog_menu_photo
(
    restaurant_id uuid     not null references catalog_restaurant (id) on delete cascade,
    position      smallint not null,
    url           text     not null,
    primary key (restaurant_id, position)
);

alter table catalog_menu_photo enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table catalog_menu_photo from %I', api_role);
                end if;
            end loop;
    end
$$;
