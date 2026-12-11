create table interactions_swipe
(
    id            uuid                     not null primary key,
    user_id       uuid                     not null,
    restaurant_id uuid                     not null,
    action        text                     not null check (action in ('like', 'skip', 'save')),
    deck_id       uuid,
    position      int,
    dwell_ms      int,
    client_ts     timestamp with time zone not null,
    created_at    timestamp with time zone not null default now(),
    undone_at     timestamp with time zone
);

create index interactions_swipe_user_idx on interactions_swipe (user_id, created_at);

create table interactions_saved
(
    user_id       uuid                     not null,
    restaurant_id uuid                     not null,
    saved_at      timestamp with time zone not null default now(),
    primary key (user_id, restaurant_id)
);

alter table interactions_swipe enable row level security;
alter table interactions_saved enable row level security;
