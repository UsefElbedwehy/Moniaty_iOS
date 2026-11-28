-- "Free for all providers" (dashboard → Settings → Subscriptions). While app_config.providers_free
-- is true, every approved provider is listed whatever their trial or plan dates, gets the trial
-- plan's limits (Diamond by default), and the daily job sends no trial or plan reminders. The apps
-- hide plans, trials and subscriptions entirely. Turning it off restores the trial + plans model.

create or replace function public.providers_free() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((get_config() ->> 'providers_free')::boolean, false);
$$;

create or replace function public.provider_is_listed(p_provider uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from providers p
    where p.id = p_provider and p.status = 'approved'
      and (providers_free()
           or p.trial_ends_at > now()
           or exists (select 1 from provider_subscriptions s where s.provider_id = p.id and s.status = 'active'
                        and s.starts_at <= now() and s.ends_at > now())));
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
             and paid_until(p.id) is null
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

revoke all on function public.process_subscriptions() from public, anon, authenticated;

-- The owner's decision (Nov 2026): Munyati is free for providers for now.
update public.app_config
set config = config || jsonb_build_object('providers_free', true)
where id = 1 and not (config ? 'providers_free');
