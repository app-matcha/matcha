create table identity_profile
(
    user_id       uuid                     not null primary key,
    is_guest      boolean                  not null,
    name          text,
    username      text,
    home_area_id  text,
    member_since  date                     not null default current_date,
    onboarded_at  timestamp with time zone,
    created_at    timestamp with time zone not null default now(),
    updated_at    timestamp with time zone not null default now(),
    constraint identity_profile_username_format check (username ~ '^[a-z0-9_.]{3,30}$'),
    constraint identity_profile_name_length check (char_length(name) between 1 and 50),
    constraint identity_profile_area_length check (char_length(home_area_id) between 1 and 64)
);

create unique index identity_profile_username_idx on identity_profile (lower(username));

create table identity_preferences
(
    user_id               uuid                     not null primary key references identity_profile (user_id) on delete cascade,
    cravings              text[]                   not null default '{}',
    dietary               text[]                   not null default '{}',
    price_levels          int[]                    not null default '{}',
    notifications_enabled boolean                  not null default false,
    use_location          boolean                  not null default false,
    updated_at            timestamp with time zone not null default now(),
    constraint identity_preferences_cravings_max check (cardinality(cravings) <= 20),
    constraint identity_preferences_dietary_values check (dietary <@ array ['vegetarian', 'vegan', 'gluten_free']),
    constraint identity_preferences_price_values check (price_levels <@ array [1, 2, 3, 4])
);

create table identity_closed_account
(
    user_id   uuid                     not null primary key,
    reason    text                     not null check (reason in ('deleted', 'merged')),
    closed_at timestamp with time zone not null default now()
);

alter table identity_profile enable row level security;
alter table identity_preferences enable row level security;
alter table identity_closed_account enable row level security;

do
$$
    declare
        api_role text;
    begin
        foreach api_role in array array ['anon', 'authenticated', 'service_role']
            loop
                if exists (select 1 from pg_roles where rolname = api_role) then
                    execute format('revoke all on table identity_profile, identity_preferences, identity_closed_account from %I', api_role);
                end if;
            end loop;
    end
$$;
