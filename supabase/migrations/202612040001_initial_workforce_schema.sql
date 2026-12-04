create extension if not exists pgcrypto;

create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique,
  timezone text not null default 'Asia/Kolkata',
  country_code text not null default 'IN',
  currency_code text not null default 'INR',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.memberships (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','manager','employee')),
  created_at timestamptz not null default now(),
  unique (organization_id, user_id)
);
create index if not exists memberships_user_idx on public.memberships(user_id);

create table if not exists public.employees (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  auth_user_id uuid references auth.users(id) on delete set null,
  employee_code text,
  first_name text not null,
  last_name text not null,
  work_email text,
  phone text,
  department text,
  job_title text,
  employment_type text not null default 'full_time' check (employment_type in ('full_time','part_time','contract','intern')),
  employment_status text not null default 'active' check (employment_status in ('active','inactive','on_leave','terminated')),
  joined_on date,
  manager_id uuid references public.employees(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, employee_code)
);
create index if not exists employees_org_idx on public.employees(organization_id);
create index if not exists employees_auth_user_idx on public.employees(auth_user_id);

create table if not exists public.attendance_entries (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  employee_id uuid not null references public.employees(id) on delete cascade,
  work_date date not null default current_date,
  check_in_at timestamptz,
  check_out_at timestamptz,
  source text not null default 'web' check (source in ('web','mobile','admin','import')),
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (check_out_at is null or check_in_at is not null),
  unique (employee_id, work_date)
);
create index if not exists attendance_org_date_idx on public.attendance_entries(organization_id, work_date desc);

create table if not exists public.leave_types (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  annual_allowance numeric(6,2) not null default 0 check (annual_allowance >= 0),
  paid boolean not null default true,
  created_at timestamptz not null default now(),
  unique (organization_id, name)
);

create table if not exists public.leave_requests (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  employee_id uuid not null references public.employees(id) on delete cascade,
  leave_type_id uuid references public.leave_types(id) on delete set null,
  start_date date not null,
  end_date date not null,
  days numeric(6,2) not null check (days > 0),
  reason text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','cancelled')),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  check (end_date >= start_date)
);
create index if not exists leave_org_status_idx on public.leave_requests(organization_id, status, start_date);

create table if not exists public.shifts (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  employee_id uuid not null references public.employees(id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  break_minutes integer not null default 0 check (break_minutes >= 0),
  status text not null default 'scheduled' check (status in ('scheduled','completed','cancelled')),
  created_at timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index if not exists shifts_org_start_idx on public.shifts(organization_id, starts_at);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  description text,
  assigned_to uuid references public.employees(id) on delete set null,
  created_by uuid references auth.users(id) on delete set null,
  due_at timestamptz,
  priority text not null default 'normal' check (priority in ('low','normal','high','urgent')),
  status text not null default 'todo' check (status in ('todo','in_progress','done','cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists tasks_org_status_idx on public.tasks(organization_id, status, due_at);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null unique references public.organizations(id) on delete cascade,
  plan_code text not null default 'free' check (plan_code in ('free','starter','growth','business')),
  status text not null default 'active' check (status in ('trialing','active','past_due','cancelled','expired')),
  billing_provider text,
  provider_customer_id text,
  provider_subscription_id text,
  current_period_start timestamptz,
  current_period_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.is_org_member(target_org uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.memberships m where m.organization_id = target_org and m.user_id = auth.uid()) $$;

create or replace function public.has_org_role(target_org uuid, allowed_roles text[])
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.memberships m where m.organization_id = target_org and m.user_id = auth.uid() and m.role = any(allowed_roles)) $$;

alter table public.organizations enable row level security;
alter table public.memberships enable row level security;
alter table public.employees enable row level security;
alter table public.attendance_entries enable row level security;
alter table public.leave_types enable row level security;
alter table public.leave_requests enable row level security;
alter table public.shifts enable row level security;
alter table public.tasks enable row level security;
alter table public.subscriptions enable row level security;

create policy "members can view their organizations" on public.organizations for select using (public.is_org_member(id));
create policy "owners and admins update organizations" on public.organizations for update using (public.has_org_role(id, array['owner','admin'])) with check (public.has_org_role(id, array['owner','admin']));
create policy "members can view memberships" on public.memberships for select using (public.is_org_member(organization_id));
create policy "owners and admins manage memberships" on public.memberships for all using (public.has_org_role(organization_id, array['owner','admin'])) with check (public.has_org_role(organization_id, array['owner','admin']));
create policy "members view employees" on public.employees for select using (public.is_org_member(organization_id));
create policy "admins manage employees" on public.employees for all using (public.has_org_role(organization_id, array['owner','admin','manager'])) with check (public.has_org_role(organization_id, array['owner','admin','manager']));
create policy "members view attendance" on public.attendance_entries for select using (public.is_org_member(organization_id));
create policy "employees and managers manage attendance" on public.attendance_entries for all using (public.has_org_role(organization_id, array['owner','admin','manager']) or exists (select 1 from public.employees e where e.id = employee_id and e.auth_user_id = auth.uid())) with check (public.has_org_role(organization_id, array['owner','admin','manager']) or exists (select 1 from public.employees e where e.id = employee_id and e.auth_user_id = auth.uid()));
create policy "members view leave types" on public.leave_types for select using (public.is_org_member(organization_id));
create policy "admins manage leave types" on public.leave_types for all using (public.has_org_role(organization_id, array['owner','admin'])) with check (public.has_org_role(organization_id, array['owner','admin']));
create policy "members view leave requests" on public.leave_requests for select using (public.is_org_member(organization_id));
create policy "employees submit leave requests" on public.leave_requests for insert with check (public.is_org_member(organization_id) and exists (select 1 from public.employees e where e.id = employee_id and e.auth_user_id = auth.uid()));
create policy "managers review leave requests" on public.leave_requests for update using (public.has_org_role(organization_id, array['owner','admin','manager'])) with check (public.has_org_role(organization_id, array['owner','admin','manager']));
create policy "members view shifts" on public.shifts for select using (public.is_org_member(organization_id));
create policy "managers manage shifts" on public.shifts for all using (public.has_org_role(organization_id, array['owner','admin','manager'])) with check (public.has_org_role(organization_id, array['owner','admin','manager']));
create policy "members view tasks" on public.tasks for select using (public.is_org_member(organization_id));
create policy "managers manage tasks" on public.tasks for all using (public.has_org_role(organization_id, array['owner','admin','manager'])) with check (public.has_org_role(organization_id, array['owner','admin','manager']));
create policy "members view subscription" on public.subscriptions for select using (public.is_org_member(organization_id));
create policy "owners manage subscription" on public.subscriptions for all using (public.has_org_role(organization_id, array['owner'])) with check (public.has_org_role(organization_id, array['owner']));

-- Subscription seat caps are enforced by trusted server-side code, never by client-side UI alone.
