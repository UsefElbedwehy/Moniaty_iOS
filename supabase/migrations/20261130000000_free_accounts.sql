-- Free accounts: an admin can give any provider a plan for free with no end date (dashboard →
-- provider → "Free account"). A paid period, if any, still takes precedence while it runs. Removing
-- the free account returns the provider to the normal trial + plans rules. Audited.

alter table public.providers
  add column if not exists free_plan_id text references public.subscription_plans (id),
  add column if not exists free_note text,
  add column if not exists free_granted_at timestamptz,
  add column if not exists free_granted_by uuid;

-- The plan whose limits apply now: paid, else the free account's, else the trial plan.
create or replace function public.provider_plan(p_provider uuid) returns public.subscription_plans
language sql stable security definer set search_path = public as $$
  select pl.* from subscription_plans pl
  where pl.id = coalesce((current_subscription(p_provider)).plan_id,
                         (select free_plan_id from providers where id = p_provider),
                         get_config() ->> 'trial_plan_id', 'diamond');
$$;

create or replace function public.provider_is_listed(p_provider uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from providers p
    where p.id = p_provider and p.status = 'approved'
      and (providers_free()
           or p.free_plan_id is not null
           or p.trial_ends_at > now()
           or exists (select 1 from provider_subscriptions s where s.provider_id = p.id and s.status = 'active'
                        and s.starts_at <= now() and s.ends_at > now())));
$$;

-- Search placement and the featured badge: the paid plan, else the free account's plan.
create or replace function public.provider_boost(p_provider uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce((select pl.search_boost from subscription_plans pl
                   where pl.id = coalesce((current_subscription(p_provider)).plan_id,
                                          (select free_plan_id from providers where id = p_provider))), 0);
$$;

create or replace function public.provider_is_featured(p_provider uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select pl.is_featured from subscription_plans pl
                   where pl.id = coalesce((current_subscription(p_provider)).plan_id,
                                          (select free_plan_id from providers where id = p_provider))), false);
$$;

-- A free account reads as "subscribed" with source "free_account" and no end date.
create or replace function public.provider_entitlement(p_provider uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  v_provider providers%rowtype;
  v_current provider_subscriptions%rowtype := current_subscription(p_provider);
  v_next provider_subscriptions%rowtype;
  v_free boolean;
begin
  select * into v_provider from providers where id = p_provider;
  select * into v_next from provider_subscriptions
  where provider_id = p_provider and status = 'active' and starts_at > now()
  order by starts_at limit 1;
  v_free := v_current.id is null and v_provider.free_plan_id is not null and v_provider.status = 'approved';
  return jsonb_build_object(
    'state', case
      when v_current.id is not null or v_free then 'subscribed'
      when v_provider.status <> 'approved' then 'pending'
      when v_provider.trial_ends_at > now() then 'trial'
      else 'expired' end,
    'plan_id', (provider_plan(p_provider)).id,
    'source', case when v_free then 'free_account' else v_current.source::text end,
    'trial_ends_at', v_provider.trial_ends_at,
    'period_ends_at', v_current.ends_at,
    'paid_until', paid_until(p_provider),
    'next_plan_id', v_next.plan_id,
    'next_starts_at', v_next.starts_at,
    'is_listed', provider_is_listed(p_provider));
end;
$$;

create or replace function public.process_subscriptions() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  r record;
  v_days int;
  v_enforced int := 0;
  v_reminded int := 0;
begin
  -- A queued smaller plan may have started since yesterday.
  for r in select p.id from providers p
           where p.status = 'approved'
             and (select count(*) from services s where s.provider_id = p.id and s.status = 'active')
                 > ((provider_limits(p.id)) ->> 'max_services')::int
  loop
    v_enforced := v_enforced + enforce_plan_limits(r.id);
  end loop;

  -- Free for everyone: no trial or plan reminders.
  if providers_free() then
    return jsonb_build_object('enforced', v_enforced, 'reminded', 0, 'free', true);
  end if;

  -- Trial ending in 14 / 7 / 3 / 1 days, with nothing paid to follow it.
  for r in select p.id, p.trial_ends_at from providers p
           where p.status = 'approved' and p.trial_ends_at > now() and p.trial_ends_at < now() + interval '15 days'
             and paid_until(p.id) is null and p.free_plan_id is null
  loop
    v_days := days_until(r.trial_ends_at);
    if v_days in (14, 7, 3, 1) and remind_once(r.id, 'trial_ending_' || v_days, r.trial_ends_at) then
      perform notify_user(r.id, 'trial_ending', 'تنتهي فترتك المجانية قريباً', 'Your free trial ends soon',
        'باقي ' || v_days || ' يوم على نهاية الفترة المجانية. اختاري باقتك لتبقى خدماتك ظاهرة للعرائس.',
        v_days || ' days left in your free trial. Choose a plan to keep your services visible to brides.',
        'https://munyati.co/plans', v_days <= 7);
      v_reminded := v_reminded + 1;
    end if;
  end loop;

  -- Paid time ending in 7 / 3 / 1 days, with nothing queued after it.
  for r in select p.id, paid_until(p.id) as until from providers p
           where p.status = 'approved' and paid_until(p.id) between now() and now() + interval '8 days'
  loop
    v_days := days_until(r.until);
    if v_days in (7, 3, 1) and remind_once(r.id, 'subscription_ending_' || v_days, r.until) then
      perform notify_user(r.id, 'subscription_ending', 'اشتراكك ينتهي قريباً', 'Your plan ends soon',
        'باقي ' || v_days || ' يوم على نهاية اشتراكك. جدّديه لتبقى خدماتك ظاهرة.',
        v_days || ' days left on your plan. Renew it to keep your services visible.',
        'https://munyati.co/plans', true);
      v_reminded := v_reminded + 1;
    end if;
  end loop;

  -- Listing ended in the last day (trial or paid time over, nothing after it).
  for r in select p.id, greatest(p.trial_ends_at,
                                 (select max(ends_at) from provider_subscriptions s where s.provider_id = p.id and s.status = 'active')) as ended
           from providers p
           where p.status = 'approved' and not provider_is_listed(p.id)
  loop
    if r.ended between now() - interval '1 day' and now()
       and remind_once(r.id, 'listing_hidden', r.ended) then
      perform notify_user(r.id, 'listing_hidden', 'خدماتك مخفية الآن', 'Your services are hidden',
        'انتهت فترتك. خدماتك محفوظة وستظهر للعرائس فور اشتراكك.',
        'Your period ended. Your services are saved and come back as soon as you subscribe.',
        'https://munyati.co/plans', true);
      v_reminded := v_reminded + 1;
    end if;
  end loop;

  return jsonb_build_object('enforced', v_enforced, 'reminded', v_reminded);
end;
$$;


-- Sets (p_plan) or removes (null) a provider's free account.
create or replace function public.admin_set_free_account(p_provider uuid, p_plan text, p_note text default null)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_before providers%rowtype;
  v_after providers%rowtype;
begin
  perform require_admin_permission('subscriptions.manage');
  select * into v_before from providers where id = p_provider for update;
  if not found then raise exception 'provider not found' using errcode = 'P0002'; end if;
  if p_plan is not null and not exists (select 1 from subscription_plans where id = p_plan) then
    raise exception 'unknown plan' using errcode = '22023';
  end if;
  update providers set
    free_plan_id = p_plan,
    free_note = case when p_plan is null then null else nullif(trim(p_note), '') end,
    free_granted_at = case when p_plan is null then null else now() end,
    free_granted_by = case when p_plan is null then null else auth.uid() end
  where id = p_provider
  returning * into v_after;
  insert into admin_audit_log (admin_id, action, entity_type, entity_id, before, after, reason)
  values (auth.uid(), case when p_plan is null then 'free_account_removed' else 'free_account_set' end,
          'providers', p_provider::text,
          jsonb_build_object('free_plan_id', v_before.free_plan_id, 'free_note', v_before.free_note),
          jsonb_build_object('free_plan_id', v_after.free_plan_id, 'free_note', v_after.free_note),
          nullif(trim(p_note), ''));
  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.process_subscriptions() from public, anon, authenticated;
revoke all on function public.provider_plan(uuid) from public, anon, authenticated;
revoke all on function public.provider_entitlement(uuid) from public, anon, authenticated;
revoke all on function public.admin_set_free_account(uuid, text, text) from public, anon;
grant execute on function public.admin_set_free_account(uuid, text, text) to authenticated;
