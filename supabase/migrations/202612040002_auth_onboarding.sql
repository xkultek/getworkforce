-- Secure first-workspace creation. A signed-in user becomes the owner atomically.
create or replace function public.create_organization_for_current_user(organization_name text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  new_org_id uuid;
  clean_name text;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  clean_name := btrim(organization_name);
  if length(clean_name) < 2 or length(clean_name) > 120 then
    raise exception 'Company name must be between 2 and 120 characters';
  end if;

  if exists (select 1 from public.memberships where user_id = auth.uid()) then
    raise exception 'This account already belongs to a workspace';
  end if;

  insert into public.organizations (name)
  values (clean_name)
  returning id into new_org_id;

  insert into public.memberships (organization_id, user_id, role)
  values (new_org_id, auth.uid(), 'owner');

  insert into public.subscriptions (organization_id, plan_code, status)
  values (new_org_id, 'free', 'active');

  insert into public.leave_types (organization_id, name, annual_allowance, paid)
  values
    (new_org_id, 'Annual leave', 12, true),
    (new_org_id, 'Sick leave', 6, true),
    (new_org_id, 'Unpaid leave', 0, false);

  return new_org_id;
end;
$$;

revoke all on function public.create_organization_for_current_user(text) from public;
grant execute on function public.create_organization_for_current_user(text) to authenticated;
