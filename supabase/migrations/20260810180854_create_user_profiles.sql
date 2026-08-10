
create table public.user_profiles (
    id uuid primary key default gen_random_uuid(),
    supabase_id varchar(255) not null,
    user_name varchar(255),
    phone varchar(255),
    preferences jsonb,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint user_profiles_supabase_id_unique unique (supabase_id)
);

create index ix_user_profiles_supabase_id on public.user_profiles (supabase_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

create trigger user_profiles_set_updated_at
    before update on public.user_profiles
    for each row
    execute function public.set_updated_at();

alter table public.user_profiles enable row level security;

create policy user_profiles_select_own
    on public.user_profiles for select
    to authenticated
    using (supabase_id = auth.uid()::text);

create policy user_profiles_insert_own
    on public.user_profiles for insert
    to authenticated
    with check (supabase_id = auth.uid()::text);

create policy user_profiles_update_own
    on public.user_profiles for update
    to authenticated
    using (supabase_id = auth.uid()::text)
    with check (supabase_id = auth.uid()::text);

create policy user_profiles_delete_own
    on public.user_profiles for delete
    to authenticated
    using (supabase_id = auth.uid()::text);
