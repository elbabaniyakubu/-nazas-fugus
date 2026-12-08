-- NAZAS FUGUS database schema for Supabase.
-- Run this entire file in Supabase Dashboard -> SQL Editor -> New query.
create extension if not exists pgcrypto;

create table if not exists public.membership_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text not null,
  matric text not null unique,
  faculty text not null,
  department text not null,
  level text not null,
  lga text not null,
  phone text not null unique,
  email text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  member_no text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Create the membership application automatically when a member signs up.
-- This also works when Supabase requires email confirmation before a browser session exists.
create or replace function public.handle_nazas_signup()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  if coalesce(new.raw_user_meta_data->>'full_name','') <> '' then
    insert into public.membership_applications
      (user_id, full_name, matric, faculty, department, level, lga, phone, email, status)
    values
      (new.id,
       new.raw_user_meta_data->>'full_name',
       upper(new.raw_user_meta_data->>'matric'),
       new.raw_user_meta_data->>'faculty',
       new.raw_user_meta_data->>'department',
       new.raw_user_meta_data->>'level',
       new.raw_user_meta_data->>'lga',
       new.raw_user_meta_data->>'phone',
       new.email,
       'pending')
    on conflict do nothing;
  end if;
  return new;
end;
$$;

drop trigger if exists on_nazas_auth_user_created on auth.users;
create trigger on_nazas_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_nazas_signup();

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('president')),
  created_at timestamptz not null default now()
);

create table if not exists public.association_records (
  id uuid primary key default gen_random_uuid(),
  record_type text not null check (record_type in ('announcement','event','achievement','budget','constitution','document')),
  title text not null,
  session_name text not null default '',
  body text not null default '',
  amount numeric(12,2),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create or replace function public.is_nazas_president()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.user_roles where user_id = auth.uid() and role = 'president'); $$;
revoke all on function public.is_nazas_president() from public;
grant execute on function public.is_nazas_president() to authenticated;

alter table public.membership_applications enable row level security;
alter table public.user_roles enable row level security;
alter table public.association_records enable row level security;

drop policy if exists "Applicants read own application" on public.membership_applications;
create policy "Applicants read own application" on public.membership_applications for select to authenticated using (auth.uid() = user_id or public.is_nazas_president());
drop policy if exists "Applicants submit own application" on public.membership_applications;
create policy "Applicants submit own application" on public.membership_applications for insert to authenticated with check (auth.uid() = user_id and status = 'pending' and member_no is null);
drop policy if exists "President updates applications" on public.membership_applications;
create policy "President updates applications" on public.membership_applications for update to authenticated using (public.is_nazas_president()) with check (public.is_nazas_president());

drop policy if exists "Users read own role" on public.user_roles;
create policy "Users read own role" on public.user_roles for select to authenticated using (auth.uid() = user_id or public.is_nazas_president());

drop policy if exists "Public reads association records" on public.association_records;
create policy "Public reads association records" on public.association_records for select to anon, authenticated using (true);
drop policy if exists "President manages association records" on public.association_records;
create policy "President manages association records" on public.association_records for all to authenticated using (public.is_nazas_president()) with check (public.is_nazas_president());

-- Public QR verification returns only the minimum information needed to verify a card.
create or replace function public.verify_member(lookup_member_no text)
returns table(full_name text, member_no text, department text)
language sql stable security definer set search_path = public
as $$
  select a.full_name, a.member_no, a.department
  from public.membership_applications a
  where upper(a.member_no) = upper(lookup_member_no) and a.status = 'approved'
  limit 1;
$$;
revoke all on function public.verify_member(text) from public;
grant execute on function public.verify_member(text) to anon, authenticated;

-- Assign the first President manually after that person creates an account:
-- 1) Supabase -> Authentication -> Users -> copy their User UID.
-- 2) Run this query, replacing the UUID:
-- insert into public.user_roles (user_id, role) values ('PASTE-USER-UUID-HERE', 'president');
-- Do not expose a service_role key in the website.
