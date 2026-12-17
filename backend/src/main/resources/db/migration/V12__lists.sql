create table lists_list
(
    id         uuid                     not null primary key,
    slug       text                     not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    city_id    text                     not null,
    kind       text                     not null check (kind in ('ranked', 'tagged')),
    status     text                     not null default 'draft' check (status in ('draft', 'live', 'archived')),
    title      text                     not null,
    lede       text,
    closing    text,
    cover      text,
    starts_at  timestamp with time zone,
    ends_at    timestamp with time zone,
    badge_slug text,
    featured   boolean                  not null default false,
    position   integer                  not null default 0,
    checked_on date,
    issues     text[]                   not null default '{}',
    created_at timestamp with time zone not null default now(),
    updated_at timestamp with time zone not null default now(),
    check (starts_at is null or ends_at is null or starts_at < ends_at)
);

create index lists_list_live_city_idx on lists_list (city_id, position) where status = 'live';

create table lists_item
(
    list_id        uuid     not null references lists_list (id) on delete cascade,
    position       smallint not null check (position >= 1),
    restaurant_id  uuid,
    restaurant_ref text     not null,
    place_id       text,
    name           text     not null,
    tag            text,
    blurb          text     not null,
    order_line     text,
    layout         text     not null check (layout in ('lead', 'inset', 'pair')),
    photos         smallint[] not null default '{}',
    primary key (list_id, position)
);

create index lists_item_restaurant_idx on lists_item (restaurant_id);

alter table lists_list enable row level security;
alter table lists_item enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table lists_list, lists_item from %I', api_role);
                end if;
            end loop;
    end
$$;
