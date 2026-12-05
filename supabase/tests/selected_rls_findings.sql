WITH checks AS (
  SELECT
    'services are exposed only through the public view' AS check_name,
    has_table_privilege('anon', 'public.public_services', 'SELECT')
      AND NOT has_table_privilege('anon', 'public.services', 'SELECT') AS passed
  UNION ALL
  SELECT
    'site statistics are exposed only through the public view',
    has_table_privilege('anon', 'public.public_site_stats', 'SELECT')
      AND NOT has_table_privilege('anon', 'public.site_stats', 'SELECT')
  UNION ALL
  SELECT
    'services table reads remain admin-scoped',
    EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public'
        AND tablename = 'services'
        AND policyname = 'Admins view services'
        AND qual LIKE '%has_role%'
    )
  UNION ALL
  SELECT
    'site statistics table reads remain admin-scoped',
    EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public'
        AND tablename = 'site_stats'
        AND policyname = 'Admins view site stats'
        AND qual LIKE '%has_role%'
    )
  UNION ALL
  SELECT
    'contact submissions have field limits',
    EXISTS (
      SELECT 1
      FROM pg_policies
      WHERE schemaname = 'public'
        AND tablename = 'contact_messages'
        AND policyname = 'Anyone can send contact messages'
        AND with_check LIKE '%char_length(btrim(name))%'
        AND with_check LIKE '%100%'
        AND with_check LIKE '%char_length(btrim(email))%'
        AND with_check LIKE '%255%'
        AND with_check LIKE '%char_length(btrim(phone))%'
        AND with_check LIKE '%20%'
        AND with_check LIKE '%char_length(btrim(message))%'
        AND with_check LIKE '%2000%'
        AND with_check LIKE '%email ~*%'
    )
)
SELECT 1 / CASE WHEN bool_and(passed) THEN 1 ELSE 0 END AS all_checks_passed
FROM checks;