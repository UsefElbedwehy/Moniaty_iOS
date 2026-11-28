-- The dress owners' notice («اعرضي فستانك للإيجار بـ ٢٠ ريال لمدة شهر») gets an explicit switch:
-- app_config.dress_listing.show (dashboard → Dresses → "Show the notice in the apps"). The apps
-- receive the notice only when it is true AND a contact number is set; off by default, because
-- Munyati is free for now. Decided on the server, so builds already installed follow it too.

create or replace function public.get_dress_listings(p_kind text default null) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'listings', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', d.id, 'kind', d.kind, 'image_url', d.image_url, 'price', d.price,
               'contact_phone', d.contact_phone, 'ends_on', d.starts_on + 29)
             order by d.starts_on desc, d.created_at desc)
      from dress_listings d
      where dress_listing_is_live(d) and (p_kind is null or d.kind = p_kind)), '[]'::jsonb),
    -- {"show": true, "price": 20, "days": 30, "phone": "+9665…"}; null hides the notice.
    'notice', case when coalesce((get_config() #>> '{dress_listing,show}')::boolean, false)
                    and nullif(get_config() #>> '{dress_listing,phone}', '') is not null
                   then get_config() -> 'dress_listing' end);
$$;

update public.app_config
set config = jsonb_set(config, '{dress_listing}',
                       coalesce(config -> 'dress_listing', '{}'::jsonb) || '{"show": false}'::jsonb)
where id = 1 and not coalesce(config -> 'dress_listing' ? 'show', false);
