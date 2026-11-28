-- Whether each app sells provider plans in the app (Dashboard → Settings → Subscriptions).
-- "off": the plan screens show status only (no prices, no buy button). "tap": Tap checkout.
-- Both start "off". Additive and safe to run more than once: an existing value is kept.
update public.app_config
set config = config || jsonb_build_object('plan_purchase', jsonb_build_object('ios', 'off', 'android', 'off'))
where id = 1 and not (config ? 'plan_purchase');
