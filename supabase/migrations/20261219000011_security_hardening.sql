-- DSA Path: Security Hardening Migration
-- Addresses:
--   1. Block profile role escalation on BOTH INSERT and UPDATE (not just UPDATE)
--   2. Harden SECURITY DEFINER & trigger functions with explicit search_path
--   3. Restrict public.is_admin() execution to authenticated users only
--   4. Strengthen profiles INSERT RLS policy to require role = 'learner'

begin;

-- ---------------------------------------------------------------------------
-- 1. Pin search_path on trigger/helper functions
-- ---------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.prevent_profile_role_escalation()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  jwt_role text := coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    coalesce(auth.jwt() ->> 'role', '')
  );
begin
  if jwt_role = 'service_role' or current_user in ('postgres', 'supabase_admin') then
    return new;
  end if;

  if tg_op = 'INSERT' and coalesce(new.role, 'learner') <> 'learner' then
    raise exception 'New profiles must be created with the learner role.';
  end if;

  if tg_op = 'UPDATE' and new.role is distinct from old.role then
    raise exception 'Profile role can only be updated by database administrators.';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_profiles_prevent_role_escalation on public.profiles;
create trigger trg_profiles_prevent_role_escalation
  before insert or update on public.profiles
  for each row execute function public.prevent_profile_role_escalation();

-- ---------------------------------------------------------------------------
-- 2. Strengthen profiles INSERT RLS policy (defense-in-depth with trigger)
-- ---------------------------------------------------------------------------

drop policy if exists "Users can insert their own profile" on public.profiles;
create policy "Users can insert their own profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id and role = 'learner');

-- ---------------------------------------------------------------------------
-- 3. Tighten EXECUTE privileges on public.is_admin()
-- ---------------------------------------------------------------------------

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

commit;
