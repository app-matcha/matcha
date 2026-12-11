create table interactions_rejection
(
    user_id       uuid                     not null,
    restaurant_id uuid                     not null,
    rejected_at   timestamp with time zone not null default now(),
    primary key (user_id, restaurant_id)
);

create table discovery_craving
(
    user_id    uuid   not null primary key,
    cravings   text[] not null,
    updated_at timestamp with time zone not null default now()
);

alter table interactions_rejection enable row level security;
alter table discovery_craving enable row level security;
