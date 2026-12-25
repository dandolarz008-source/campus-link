-- CampusLink Stage 4: profiles, server directory, subscriptions and usage.
-- Run once, in the Supabase SQL Editor or with `supabase db push`.
-- Clients can only read what is granted below; Row Level Security is always on.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 60),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.vpn_servers (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  city text not null,
  country_code char(2) not null,
  tier text not null default 'free' check (tier in ('free', 'premium')),
  status text not null default 'planned'
    check (status in ('planned', 'active', 'maintenance', 'retired')),
  -- Filled in when real servers exist (Stage 5). No private keys, ever.
  endpoint_host text,
  endpoint_port integer check (endpoint_port between 1 and 65535),
  wg_public_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint active_server_is_complete check (
    status <> 'active'
    or (endpoint_host is not null and endpoint_port is not null
        and wg_public_key is not null)
  )
);

create table public.plans (
  id text primary key,
  name text not null,
  price_kobo integer not null check (price_kobo >= 0),
  period_days integer check (period_days > 0),
  monthly_data_cap_mb integer check (monthly_data_cap_mb > 0),
  is_active boolean not null default false
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  plan_id text not null references public.plans (id),
  status text not null default 'pending'
    check (status in ('pending', 'active', 'expired', 'cancelled')),
  starts_at timestamptz,
  ends_at timestamptz,
  payment_provider text,
  provider_reference text unique,
  created_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);
create index subscriptions_user_idx on public.subscriptions (user_id);

-- Totals only: no browsing history, destinations or IP addresses.
create table public.usage_monthly (
  user_id uuid not null references auth.users (id) on delete cascade,
  period date not null check (extract(day from period) = 1),
  bytes_up bigint not null default 0 check (bytes_up >= 0),
  bytes_down bigint not null default 0 check (bytes_down >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, period)
);

create function public.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end $$;

create trigger profiles_updated before update on public.profiles
  for each row execute function public.set_updated_at();
create trigger vpn_servers_updated before update on public.vpn_servers
  for each row execute function public.set_updated_at();
create trigger usage_updated before update on public.usage_monthly
  for each row execute function public.set_updated_at();

-- Every new account gets a profile.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id,
          left(coalesce(new.raw_user_meta_data ->> 'display_name', ''), 60))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Accounts that already existed before this migration.
insert into public.profiles (id) select id from auth.users
  on conflict (id) do nothing;

alter table public.profiles enable row level security;
alter table public.vpn_servers enable row level security;
alter table public.plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.usage_monthly enable row level security;

revoke all on public.profiles, public.vpn_servers, public.plans,
  public.subscriptions, public.usage_monthly from anon, authenticated;

grant select on public.profiles, public.plans, public.subscriptions,
  public.usage_monthly to authenticated;
grant update (display_name) on public.profiles to authenticated;
-- Endpoint details stay hidden until the Stage 5 device flow exists.
grant select (id, code, city, country_code, tier, status)
  on public.vpn_servers to authenticated;
-- Trusted server-side code only.
grant all on public.profiles, public.vpn_servers, public.plans,
  public.subscriptions, public.usage_monthly to service_role;

create policy "read own profile" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "update own profile" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);
create policy "read listed servers" on public.vpn_servers
  for select to authenticated using (status <> 'retired');
create policy "read active plans" on public.plans
  for select to authenticated using (is_active);
create policy "read own subscriptions" on public.subscriptions
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "read own usage" on public.usage_monthly
  for select to authenticated using ((select auth.uid()) = user_id);

-- Planned locations only; none of these servers exists yet.
insert into public.vpn_servers (code, city, country_code) values
  ('gb-london', 'London', 'GB'),
  ('us-new-york', 'New York', 'US'),
  ('ng-lagos', 'Lagos', 'NG'),
  ('gh-accra', 'Accra', 'GH');

-- The data cap and premium prices are not approved yet, so none are set.
insert into public.plans (id, name, price_kobo, is_active)
  values ('free', 'Free', 0, true);
