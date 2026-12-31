-- ============================================================================
-- KB FITNESS WORLD — Production Supabase Postgres Schema
-- Applied to project: qjlmmhowvjtifyuazuje
-- ============================================================================

create extension if not exists "pgcrypto";

-- Keep updated_at current safely (immutable search_path per advisor best practices)
create or replace function public.kb_handle_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 1. Trial & Membership Leads (public intake form submits here)
-- ----------------------------------------------------------------------------
create table if not exists public.kb_leads (
  id uuid primary key default gen_random_uuid(),
  ref_code text unique not null,
  name text not null check (char_length(trim(name)) >= 2),
  phone text not null check (char_length(regexp_replace(phone, '\D', '', 'g')) >= 8),
  email text check (email is null or email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  request_type text not null default 'Free Trial' check (request_type in ('Free Trial', 'Membership')),
  primary_goal text not null,
  programs jsonb not null default '[]'::jsonb,
  preferred_batch text not null,
  start_date date not null default current_date,
  plan_id text not null,
  plan_name text not null,
  billing_cycle text not null check (billing_cycle in ('monthly', 'quarterly', 'yearly')),
  quoted_price numeric(10, 2) not null default 0 check (quoted_price >= 0),
  notes text,
  status text not null default 'New' check (status in ('New', 'Contacted', 'Trial Done', 'Joined', 'Lost')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_kb_leads_created_at on public.kb_leads (created_at desc);
create index if not exists idx_kb_leads_status on public.kb_leads (status);
create index if not exists idx_kb_leads_billing_cycle on public.kb_leads (billing_cycle);

drop trigger if exists trg_kb_leads_updated_at on public.kb_leads;
create trigger trg_kb_leads_updated_at
  before update on public.kb_leads
  for each row execute function public.kb_handle_updated_at();

-- ----------------------------------------------------------------------------
-- 2. Active Gym Members & Expiry Tracker
-- ----------------------------------------------------------------------------
create table if not exists public.kb_members (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) >= 2),
  phone text not null check (char_length(regexp_replace(phone, '\D', '', 'g')) >= 8),
  plan_id text not null,
  plan_name text not null,
  billing_cycle text not null check (billing_cycle in ('monthly', 'quarterly', 'yearly')),
  amount numeric(10, 2) not null default 0 check (amount >= 0),
  payment_status text not null default 'Paid' check (payment_status in ('Paid', 'Due', 'Partial')),
  join_date date not null default current_date,
  expiry_date date not null,
  goal text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_kb_members_created_at on public.kb_members (created_at desc);
create index if not exists idx_kb_members_expiry_date on public.kb_members (expiry_date asc);
create index if not exists idx_kb_members_payment_status on public.kb_members (payment_status);

drop trigger if exists trg_kb_members_updated_at on public.kb_members;
create trigger trg_kb_members_updated_at
  before update on public.kb_members
  for each row execute function public.kb_handle_updated_at();

-- ----------------------------------------------------------------------------
-- 3. Explicit Data API Grants + Strict Row Level Security (RLS)
-- ----------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant insert on table public.kb_leads to anon, authenticated;
grant select, update, delete on table public.kb_leads to authenticated;
grant select, insert, update, delete on table public.kb_members to authenticated;

alter table public.kb_leads enable row level security;
alter table public.kb_members enable row level security;

-- Public visitors can submit new leads ONLY (cannot read other visitors' phones/emails)
drop policy if exists "Public can insert leads" on public.kb_leads;
create policy "Public can insert leads"
  on public.kb_leads for insert
  to anon, authenticated
  with check (status = 'New');

-- Authenticated owner/staff (with non-anonymous Auth session) can manage leads & members.
-- TIP: For multi-user apps where non-staff can also sign up, add an app_metadata role check:
--   and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
drop policy if exists "Staff can read leads" on public.kb_leads;
create policy "Staff can read leads"
  on public.kb_leads for select
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can update leads" on public.kb_leads;
create policy "Staff can update leads"
  on public.kb_leads for update
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false)
  with check (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can delete leads" on public.kb_leads;
create policy "Staff can delete leads"
  on public.kb_leads for delete
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can read members" on public.kb_members;
create policy "Staff can read members"
  on public.kb_members for select
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can insert members" on public.kb_members;
create policy "Staff can insert members"
  on public.kb_members for insert
  to authenticated
  with check (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can update members" on public.kb_members;
create policy "Staff can update members"
  on public.kb_members for update
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false)
  with check (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);

drop policy if exists "Staff can delete members" on public.kb_members;
create policy "Staff can delete members"
  on public.kb_members for delete
  to authenticated
  using (coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false) = false);
