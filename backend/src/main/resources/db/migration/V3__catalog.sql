create schema if not exists extensions;
create extension if not exists postgis with schema extensions;

create table catalog_city
(
    id           text not null primary key,
    name         text not null,
    country_code text not null,
    timezone     text not null
);

create table catalog_area
(
    id         text                         not null primary key,
    city_id    text                         not null references catalog_city (id),
    name       text                         not null,
    code       text,
    boundary   geometry(MultiPolygon, 4326) not null,
    updated_at timestamp with time zone     not null default now()
);

create index catalog_area_boundary_idx on catalog_area using gist (boundary);

create table catalog_tag
(
    id    uuid not null primary key default gen_random_uuid(),
    kind  text not null check (kind in ('cuisine', 'category', 'vibe', 'dietary', 'occasion', 'review')),
    slug  text not null check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    label text not null,
    unique (slug)
);

create table catalog_restaurant
(
    id             uuid                     not null primary key,
    slug           text                     not null unique,
    status         text                     not null default 'draft' check (status in ('draft', 'live', 'paused', 'closed')),
    name           text                     not null,
    address        text,
    phone          text,
    website        text,
    location       geography(Point, 4326),
    area_id        text references catalog_area (id),
    price_level    smallint check (price_level between 1 and 4),
    rating         numeric(2, 1) check (rating between 0 and 5),
    review_count   integer check (review_count >= 0),
    hero_photo_url text,
    source         text,
    external_id    text,
    closed_reason  text,
    verified_at    timestamp with time zone,
    review_due     boolean                  not null default false,
    published_at   timestamp with time zone,
    created_at     timestamp with time zone not null default now(),
    updated_at     timestamp with time zone not null default now(),
    unique (source, external_id)
);

create index catalog_restaurant_live_area_idx on catalog_restaurant (area_id) where status = 'live';
create index catalog_restaurant_location_idx on catalog_restaurant using gist (location);
create index catalog_restaurant_review_idx on catalog_restaurant (verified_at) where status = 'live';

create table catalog_restaurant_tag
(
    restaurant_id uuid not null references catalog_restaurant (id) on delete cascade,
    tag_id        uuid not null references catalog_tag (id) on delete cascade,
    primary key (restaurant_id, tag_id)
);

create index catalog_restaurant_tag_tag_idx on catalog_restaurant_tag (tag_id);

create table catalog_opening_hours
(
    restaurant_id uuid     not null references catalog_restaurant (id) on delete cascade,
    weekday       smallint not null check (weekday between 1 and 7),
    opens_minute  smallint not null check (opens_minute between 0 and 1439),
    closes_minute smallint not null check (closes_minute between 1 and 1440),
    primary key (restaurant_id, weekday, opens_minute)
);

create table catalog_photo
(
    restaurant_id uuid     not null references catalog_restaurant (id) on delete cascade,
    position      smallint not null,
    url           text     not null,
    primary key (restaurant_id, position)
);

create table catalog_dish
(
    restaurant_id uuid     not null references catalog_restaurant (id) on delete cascade,
    position      smallint not null,
    name          text     not null,
    price_cents   integer check (price_cents >= 0),
    photo_url     text,
    primary key (restaurant_id, position)
);

create table catalog_restaurant_change
(
    id            bigint generated always as identity primary key,
    restaurant_id uuid                     not null references catalog_restaurant (id) on delete cascade,
    source        text                     not null,
    fields        text[]                   not null,
    changed_at    timestamp with time zone not null default now()
);

create index catalog_restaurant_change_restaurant_idx on catalog_restaurant_change (restaurant_id, changed_at);

insert into catalog_tag (kind, slug, label)
values ('cuisine', 'african', 'African'),
       ('cuisine', 'argentinian', 'Argentinian'),
       ('cuisine', 'armenian', 'Armenian'),
       ('cuisine', 'asian', 'Asian'),
       ('cuisine', 'brazilian', 'Brazilian'),
       ('cuisine', 'burger', 'Burger'),
       ('cuisine', 'cantonese', 'Cantonese'),
       ('cuisine', 'chinese', 'Chinese'),
       ('cuisine', 'georgian', 'Georgian'),
       ('cuisine', 'grill', 'Grill'),
       ('cuisine', 'italian', 'Italian'),
       ('cuisine', 'japanese', 'Japanese'),
       ('cuisine', 'lebanese', 'Lebanese'),
       ('cuisine', 'meat', 'Meat'),
       ('cuisine', 'mediterranean', 'Mediterranean'),
       ('cuisine', 'mexican', 'Mexican'),
       ('cuisine', 'peruvian', 'Peruvian'),
       ('cuisine', 'pizza', 'Pizza'),
       ('cuisine', 'portuguese', 'Portuguese'),
       ('cuisine', 'seafood', 'Seafood'),
       ('cuisine', 'steakhouse', 'Steakhouse'),
       ('cuisine', 'sushi', 'Sushi'),
       ('cuisine', 'tapas', 'Tapas'),
       ('cuisine', 'turkish', 'Turkish'),
       ('cuisine', 'ukrainian', 'Ukrainian'),
       ('cuisine', 'vietnamese', 'Vietnamese'),
       ('category', 'bakery', 'Bakery'),
       ('category', 'brunch', 'Brunch'),
       ('category', 'coffee', 'Coffee'),
       ('category', 'fado', 'Fado'),
       ('category', 'fine-dining', 'Fine dining'),
       ('category', 'healthy-food', 'Healthy food'),
       ('category', 'ice-cream', 'Ice cream'),
       ('category', 'juice', 'Juice'),
       ('category', 'pub', 'Pub'),
       ('category', 'snack-bar', 'Snack bar'),
       ('category', 'street-food', 'Street food');

alter table catalog_city enable row level security;
alter table catalog_area enable row level security;
alter table catalog_tag enable row level security;
alter table catalog_restaurant enable row level security;
alter table catalog_restaurant_tag enable row level security;
alter table catalog_opening_hours enable row level security;
alter table catalog_photo enable row level security;
alter table catalog_dish enable row level security;
alter table catalog_restaurant_change enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table catalog_city, catalog_area, catalog_tag, catalog_restaurant, ' ||
                                   'catalog_restaurant_tag, catalog_opening_hours, catalog_photo, catalog_dish, ' ||
                                   'catalog_restaurant_change from %I', api_role);
                    execute format('revoke all on sequence catalog_restaurant_change_id_seq from %I', api_role);
                end if;
            end loop;
    end
$$;
