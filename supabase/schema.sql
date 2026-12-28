-- Debt Quest: secure Supabase schema
-- Run this file in Supabase SQL Editor BEFORE creating profiles or debts.
-- The app uses Supabase Auth plus Row Level Security (RLS). UI hiding is not security.

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  display_name text not null,
  role text not null default 'member' check (role in ('admin', 'member')),
  country_code char(2),
  avatar_emoji text,
  must_change_password boolean not null default true,
  created_at timestamptz not null default now(),
  constraint profiles_country_code_format check (country_code is null or country_code ~ '^[A-Z]{2}$'),
  constraint profiles_username_format check (username ~ '^[a-z0-9._-]{2,32}$')
);

alter table public.profiles add column if not exists must_change_password boolean not null default true;

create table if not exists public.debts (
  id uuid primary key default gen_random_uuid(),
  debtor_user_id uuid not null references public.profiles(user_id) on delete restrict,
  creditor_user_id uuid not null references public.profiles(user_id) on delete restrict,
  amount numeric(14,2) not null check (amount > 0),
  currency char(3) not null default 'CNY' check (currency ~ '^[A-Z]{3}$'),
  item text not null check (length(trim(item)) > 0),
  reason text not null check (length(trim(reason)) > 0),
  paid boolean not null default false,
  created_by uuid not null references public.profiles(user_id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint debts_distinct_people check (debtor_user_id <> creditor_user_id)
);

create index if not exists debts_debtor_idx on public.debts(debtor_user_id, created_at desc);
create index if not exists debts_creditor_idx on public.debts(creditor_user_id, created_at desc);
create index if not exists debts_paid_idx on public.debts(paid);

create or replace function public.is_debtquest_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.user_id = auth.uid() and p.role = 'admin'
  );
$$;
revoke all on function public.is_debtquest_admin() from public;
grant execute on function public.is_debtquest_admin() to authenticated;

create or replace function public.set_debt_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists debts_set_updated_at on public.debts;
create trigger debts_set_updated_at before update on public.debts
for each row execute function public.set_debt_updated_at();

-- Members cannot change their identity, username, or role, and can update only themselves.
create or replace function public.protect_debtquest_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_debtquest_admin() then
    if new.user_id is distinct from old.user_id
       or new.username is distinct from old.username
       or new.display_name is distinct from old.display_name
       or new.role is distinct from old.role then
      raise exception 'Members may only change their own country flag and icon.';
    end if;
    if old.user_id <> auth.uid() then
      raise exception 'Members may only edit their own profile.';
    end if;
  end if;
  return new;
end;
$$;
drop trigger if exists profiles_protect_member_fields on public.profiles;
create trigger profiles_protect_member_fields before update on public.profiles
for each row execute function public.protect_debtquest_profile();

alter table public.profiles enable row level security;
alter table public.debts enable row level security;

-- Profiles: admin sees all; members see their own profile and people involved in their debts.
drop policy if exists profiles_read_self_admin_or_debt_counterparty on public.profiles;
create policy profiles_read_self_admin_or_debt_counterparty on public.profiles
for select to authenticated
using (
  user_id = auth.uid()
  or public.is_debtquest_admin()
  or exists (
    select 1 from public.debts d
    where (d.debtor_user_id = auth.uid() and d.creditor_user_id = profiles.user_id)
       or (d.creditor_user_id = auth.uid() and d.debtor_user_id = profiles.user_id)
  )
);

drop policy if exists profiles_insert_admin_members_only on public.profiles;
create policy profiles_insert_admin_members_only on public.profiles
for insert to authenticated
with check (public.is_debtquest_admin() and role = 'member');

drop policy if exists profiles_update_self_or_admin on public.profiles;
create policy profiles_update_self_or_admin on public.profiles
for update to authenticated
using (user_id = auth.uid() or public.is_debtquest_admin())
with check (user_id = auth.uid() or public.is_debtquest_admin());

drop policy if exists profiles_delete_admin_only on public.profiles;
create policy profiles_delete_admin_only on public.profiles
for delete to authenticated
using (public.is_debtquest_admin());

-- Debts: members may read only rows where they are debtor or creditor. Admin sees all.
drop policy if exists debts_read_involved_members_or_admin on public.debts;
create policy debts_read_involved_members_or_admin on public.debts
for select to authenticated
using (
  public.is_debtquest_admin()
  or debtor_user_id = auth.uid()
  or creditor_user_id = auth.uid()
);

drop policy if exists debts_insert_admin_only on public.debts;
create policy debts_insert_admin_only on public.debts
for insert to authenticated
with check (public.is_debtquest_admin() and created_by = auth.uid());

drop policy if exists debts_update_admin_only on public.debts;
create policy debts_update_admin_only on public.debts
for update to authenticated
using (public.is_debtquest_admin())
with check (public.is_debtquest_admin());

drop policy if exists debts_delete_admin_only on public.debts;
create policy debts_delete_admin_only on public.debts
for delete to authenticated
using (public.is_debtquest_admin());

-- Grants are deliberately narrow for profiles. Members cannot update identity or role columns.
grant usage on schema public to authenticated;
grant select, insert, delete on public.profiles to authenticated;
revoke update on public.profiles from authenticated;
grant update (display_name, country_code, avatar_emoji, must_change_password) on public.profiles to authenticated;
grant select, insert, update, delete on public.debts to authenticated;

-- Enable realtime updates when the standard Supabase publication exists.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'debts') then
      execute 'alter publication supabase_realtime add table public.debts';
    end if;
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'profiles') then
      execute 'alter publication supabase_realtime add table public.profiles';
    end if;
  end if;
end $$;

-- Important: the Eyyub admin profile is assigned in setup-users.sql using the Auth UID.
-- Do not let public sign-ups create profiles or choose the admin role.
