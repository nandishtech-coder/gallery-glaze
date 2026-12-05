CREATE OR REPLACE VIEW public.public_services WITH (security_invoker = false) AS
SELECT id, title, description, price, price_suffix, features, popular, cta_label, sort_order, discount_percent
FROM public.services;

GRANT SELECT ON public.public_services TO anon, authenticated;

CREATE OR REPLACE VIEW public.public_site_stats WITH (security_invoker = false) AS
SELECT heading, subheading, projects_count, projects_label, success_rate, success_label,
       hero_stat1_value, hero_stat1_label, hero_stat2_value, hero_stat2_label,
       hero_stat3_value, hero_stat3_label, hero_stat4_value, hero_stat4_label
FROM public.site_stats;

GRANT SELECT ON public.public_site_stats TO anon, authenticated;

REVOKE SELECT ON TABLE public.services FROM anon;
REVOKE SELECT ON TABLE public.site_stats FROM anon;

DROP POLICY IF EXISTS "Public can view services" ON public.services;
CREATE POLICY "Admins view services" ON public.services
  FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::public.app_role));

DROP POLICY IF EXISTS "Public can view site stats" ON public.site_stats;
CREATE POLICY "Admins view site stats" ON public.site_stats
  FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::public.app_role));

DROP POLICY IF EXISTS "Anyone can send contact messages" ON public.contact_messages;
CREATE POLICY "Anyone can send contact messages" ON public.contact_messages
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    char_length(btrim(name)) BETWEEN 1 AND 100
    AND char_length(btrim(email)) BETWEEN 3 AND 255
    AND email = btrim(email)
    AND email ~* '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'
    AND char_length(btrim(phone)) BETWEEN 1 AND 20
    AND phone = btrim(phone)
    AND char_length(btrim(message)) BETWEEN 1 AND 2000
    AND message = btrim(message)
  );

COMMENT ON VIEW public.public_services IS 'Public website projection; excludes internal timestamps.';
COMMENT ON VIEW public.public_site_stats IS 'Public website projection; excludes internal timestamps.';