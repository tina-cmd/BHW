-- HealthSync full schema bootstrap
-- Run this in Supabase SQL Editor for a fresh project.

create extension if not exists pgcrypto;

-- Updated-at trigger helper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Core tables
create table if not exists public.notifications (
  id bigint generated always as identity primary key,
  target_role text not null,
  type text,
  title text,
  message text,
  icon text,
  color text,
  link text,
  is_read boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id bigint generated always as identity primary key,
  text text not null,
  description text,
  start date not null,
  "end" date not null,
  type text not null default 'event',
  locked boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.household_heads (
  head_id bigint generated always as identity primary key,
  barangay text,
  purok text,
  lastname text,
  firstname text,
  middlename text,
  suffix text,
  no_of_families integer,
  birthdate date,
  age integer,
  sex text,
  civil_status text,
  contact_number text,
  occupation text,
  population integer,
  female_count integer,
  male_count integer,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.household_members (
  member_id bigint generated always as identity primary key,
  head_id bigint references public.household_heads(head_id) on delete cascade,
  barangay text,
  date_visit date,
  relationship text,
  lastname text,
  firstname text,
  middlename text,
  suffix text,
  birthdate date,
  age integer,
  sex text,
  civil_status text,
  education text,
  religion text,
  ethnicity text,
  is_4ps_member boolean not null default false,
  household_id_4ps text,
  philhealth_id text,
  membership_type text,
  philhealth_category text,
  medical_history text,
  age_group text,
  lmp date,
  using_fp_method boolean not null default false,
  fp_method_used text,
  fp_status text,
  water_source text,
  toilet_facility text,
  is_pregnant boolean not null default false,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.childcare_vitamina_records (
  id bigint generated always as identity primary key,
  purok text,
  lastname text,
  firstname text,
  middlename text,
  suffix text,
  age integer,
  birthdate date,
  gender text,
  mother_name text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.family_planning_records (
  id bigint generated always as identity primary key,
  surname text,
  firstname text,
  mother_name text,
  sex text,
  birthday date,
  age integer,
  purok text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.deworming_records (
  id bigint generated always as identity primary key,
  lastname text,
  firstname text,
  middlename text,
  mother_name text,
  sex text,
  birthday date,
  age integer,
  purok text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.wra_records (
  id bigint generated always as identity primary key,
  purok text,
  lastname text,
  firstname text,
  middlename text,
  suffix text,
  age integer,
  birthdate date,
  se_status text,
  civil_status text,
  plano_manganak text,
  karun boolean not null default false,
  spacing boolean not null default false,
  limiting boolean not null default false,
  fecund boolean not null default false,
  infecund boolean not null default false,
  fb_method text,
  fb_type text,
  fb_date date,
  change_method text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.cervical_screening_records (
  id bigint generated always as identity primary key,
  purok text,
  lastname text,
  firstname text,
  middlename text,
  suffix text,
  age integer,
  birthdate date,
  screened text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.medicine (
  medicine_id bigint generated always as identity primary key,
  name text not null,
  quantity integer not null default 0,
  expiration date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint medicine_quantity_nonnegative check (quantity >= 0)
);

create table if not exists public.tools (
  tool_id bigint generated always as identity primary key,
  name text not null,
  quantity integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint tools_quantity_nonnegative check (quantity >= 0)
);

create table if not exists public.borrower_profiles (
  borrower_id uuid primary key default gen_random_uuid(),
  member_id bigint references public.household_members(member_id) on delete set null,
  head_id bigint references public.household_heads(head_id) on delete set null,
  firstname text,
  lastname text,
  middlename text,
  suffix text,
  purok text,
  barangay text,
  is_archived boolean not null default false,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.medicine_transactions (
  transaction_id bigint generated always as identity primary key,
  medicine_id bigint references public.medicine(medicine_id) on delete set null,
  borrower_id uuid references public.borrower_profiles(borrower_id) on delete set null,
  medicine_name text,
  quantity integer not null,
  transaction_type text not null default 'request',
  recipient_name text,
  recipient_purok text,
  purpose text,
  prescribed_by text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint medicine_transactions_quantity_positive check (quantity > 0)
);

create table if not exists public.tool_transactions (
  transaction_id bigint generated always as identity primary key,
  tool_id bigint references public.tools(tool_id) on delete set null,
  borrower_id uuid references public.borrower_profiles(borrower_id) on delete set null,
  tool_name text,
  quantity integer not null,
  transaction_type text not null default 'borrow',
  status text default 'borrowed',
  recipient_name text,
  recipient_purok text,
  expected_return_date timestamptz,
  return_date timestamptz,
  return_quantity integer,
  purpose text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint tool_transactions_quantity_positive check (quantity > 0)
);

-- Indexes used by app filters
create index if not exists idx_notifications_role_read_created on public.notifications (target_role, is_read, created_at desc);
create index if not exists idx_events_start on public.events (start);
create index if not exists idx_household_heads_barangay_archived on public.household_heads (barangay, is_archived);
create index if not exists idx_household_members_head_archived on public.household_members (head_id, is_archived);
create index if not exists idx_household_members_barangay on public.household_members (barangay);
create index if not exists idx_childcare_archived_created on public.childcare_vitamina_records (is_archived, created_at);
create index if not exists idx_family_planning_archived_created on public.family_planning_records (is_archived, created_at);
create index if not exists idx_deworming_archived_created on public.deworming_records (is_archived, created_at);
create index if not exists idx_wra_archived_created on public.wra_records (is_archived, created_at);
create index if not exists idx_cervical_archived_created on public.cervical_screening_records (is_archived, created_at);
create index if not exists idx_medicine_name on public.medicine (name);
create index if not exists idx_tools_name on public.tools (name);
create index if not exists idx_borrower_profiles_member on public.borrower_profiles (member_id);
create index if not exists idx_borrower_profiles_head on public.borrower_profiles (head_id);
create index if not exists idx_medicine_tx_created on public.medicine_transactions (created_at desc);
create index if not exists idx_medicine_tx_borrower on public.medicine_transactions (borrower_id);
create index if not exists idx_tool_tx_created on public.tool_transactions (created_at desc);
create index if not exists idx_tool_tx_borrower_status on public.tool_transactions (borrower_id, status);

-- Updated-at triggers
create or replace trigger trg_events_updated_at
before update on public.events
for each row execute function public.set_updated_at();

create or replace trigger trg_household_heads_updated_at
before update on public.household_heads
for each row execute function public.set_updated_at();

create or replace trigger trg_household_members_updated_at
before update on public.household_members
for each row execute function public.set_updated_at();

create or replace trigger trg_childcare_updated_at
before update on public.childcare_vitamina_records
for each row execute function public.set_updated_at();

create or replace trigger trg_family_planning_updated_at
before update on public.family_planning_records
for each row execute function public.set_updated_at();

create or replace trigger trg_deworming_updated_at
before update on public.deworming_records
for each row execute function public.set_updated_at();

create or replace trigger trg_wra_updated_at
before update on public.wra_records
for each row execute function public.set_updated_at();

create or replace trigger trg_cervical_updated_at
before update on public.cervical_screening_records
for each row execute function public.set_updated_at();

create or replace trigger trg_medicine_updated_at
before update on public.medicine
for each row execute function public.set_updated_at();

create or replace trigger trg_tools_updated_at
before update on public.tools
for each row execute function public.set_updated_at();

create or replace trigger trg_borrower_profiles_updated_at
before update on public.borrower_profiles
for each row execute function public.set_updated_at();

create or replace trigger trg_medicine_tx_updated_at
before update on public.medicine_transactions
for each row execute function public.set_updated_at();

create or replace trigger trg_tool_tx_updated_at
before update on public.tool_transactions
for each row execute function public.set_updated_at();

-- RPC used by BhwView/BhwManagement
create or replace function public.update_user_metadata(p_user_id uuid, p_metadata jsonb)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  caller_role text;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated';
  end if;

  caller_role := coalesce(auth.jwt() -> 'user_metadata' ->> 'role', '');

  if caller_role <> 'Admin' and auth.uid() <> p_user_id then
    raise exception 'Not authorized to update this user';
  end if;

  update auth.users
  set raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || coalesce(p_metadata, '{}'::jsonb)
  where id = p_user_id;
end;
$$;

grant execute on function public.update_user_metadata(uuid, jsonb) to authenticated;

-- Grants
grant usage on schema public to anon, authenticated;
grant all on all tables in schema public to authenticated;
grant select on all tables in schema public to anon;
grant usage, select on all sequences in schema public to anon, authenticated;

-- RLS and permissive policies for authenticated users
alter table public.notifications enable row level security;
alter table public.events enable row level security;
alter table public.household_heads enable row level security;
alter table public.household_members enable row level security;
alter table public.childcare_vitamina_records enable row level security;
alter table public.family_planning_records enable row level security;
alter table public.deworming_records enable row level security;
alter table public.wra_records enable row level security;
alter table public.cervical_screening_records enable row level security;
alter table public.medicine enable row level security;
alter table public.tools enable row level security;
alter table public.borrower_profiles enable row level security;
alter table public.medicine_transactions enable row level security;
alter table public.tool_transactions enable row level security;

drop policy if exists p_notifications_authenticated_all on public.notifications;
create policy p_notifications_authenticated_all on public.notifications
for all to authenticated
using (true)
with check (true);

drop policy if exists p_events_authenticated_all on public.events;
create policy p_events_authenticated_all on public.events
for all to authenticated
using (true)
with check (true);

drop policy if exists p_household_heads_authenticated_all on public.household_heads;
create policy p_household_heads_authenticated_all on public.household_heads
for all to authenticated
using (true)
with check (true);

drop policy if exists p_household_members_authenticated_all on public.household_members;
create policy p_household_members_authenticated_all on public.household_members
for all to authenticated
using (true)
with check (true);

drop policy if exists p_childcare_authenticated_all on public.childcare_vitamina_records;
create policy p_childcare_authenticated_all on public.childcare_vitamina_records
for all to authenticated
using (true)
with check (true);

drop policy if exists p_family_planning_authenticated_all on public.family_planning_records;
create policy p_family_planning_authenticated_all on public.family_planning_records
for all to authenticated
using (true)
with check (true);

drop policy if exists p_deworming_authenticated_all on public.deworming_records;
create policy p_deworming_authenticated_all on public.deworming_records
for all to authenticated
using (true)
with check (true);

drop policy if exists p_wra_authenticated_all on public.wra_records;
create policy p_wra_authenticated_all on public.wra_records
for all to authenticated
using (true)
with check (true);

drop policy if exists p_cervical_authenticated_all on public.cervical_screening_records;
create policy p_cervical_authenticated_all on public.cervical_screening_records
for all to authenticated
using (true)
with check (true);

drop policy if exists p_medicine_authenticated_all on public.medicine;
create policy p_medicine_authenticated_all on public.medicine
for all to authenticated
using (true)
with check (true);

drop policy if exists p_tools_authenticated_all on public.tools;
create policy p_tools_authenticated_all on public.tools
for all to authenticated
using (true)
with check (true);

drop policy if exists p_borrower_profiles_authenticated_all on public.borrower_profiles;
create policy p_borrower_profiles_authenticated_all on public.borrower_profiles
for all to authenticated
using (true)
with check (true);

drop policy if exists p_medicine_tx_authenticated_all on public.medicine_transactions;
create policy p_medicine_tx_authenticated_all on public.medicine_transactions
for all to authenticated
using (true)
with check (true);

drop policy if exists p_tool_tx_authenticated_all on public.tool_transactions;
create policy p_tool_tx_authenticated_all on public.tool_transactions
for all to authenticated
using (true)
with check (true);

-- Storage bucket used by profile uploads
insert into storage.buckets (id, name, public)
values ('profile-pictures', 'profile-pictures', true)
on conflict (id) do nothing;

drop policy if exists p_profile_pictures_public_read on storage.objects;
create policy p_profile_pictures_public_read
on storage.objects
for select
to public
using (bucket_id = 'profile-pictures');

drop policy if exists p_profile_pictures_auth_insert on storage.objects;
create policy p_profile_pictures_auth_insert
on storage.objects
for insert
to authenticated
with check (bucket_id = 'profile-pictures');

drop policy if exists p_profile_pictures_auth_update on storage.objects;
create policy p_profile_pictures_auth_update
on storage.objects
for update
to authenticated
using (bucket_id = 'profile-pictures')
with check (bucket_id = 'profile-pictures');

drop policy if exists p_profile_pictures_auth_delete on storage.objects;
create policy p_profile_pictures_auth_delete
on storage.objects
for delete
to authenticated
using (bucket_id = 'profile-pictures');
