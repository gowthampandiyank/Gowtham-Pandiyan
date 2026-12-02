-- SECURITY HARDENING (2026): database-backed administrator authorization
-- =========================================================================
-- Admins are provisioned explicitly by a trusted project owner in the
-- Supabase SQL editor. Never expose service_role credentials in the browser.
CREATE TABLE IF NOT EXISTS public.portfolio_admins (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.portfolio_admins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.portfolio_admins FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.is_portfolio_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.portfolio_admins AS admins
    WHERE admins.user_id = (SELECT auth.uid())
  );
$$;

REVOKE ALL ON FUNCTION public.is_portfolio_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_portfolio_admin() TO authenticated;

-- Recreate public read-only access and remove previous permissive policies.
DROP POLICY IF EXISTS "Public can view site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Public can view skills" ON public.skills;
DROP POLICY IF EXISTS "Public can view projects" ON public.projects;
DROP POLICY IF EXISTS "Public can view experience" ON public.experience;
DROP POLICY IF EXISTS "Anyone can submit contact message" ON public.contact_messages;
CREATE POLICY "Public can view site settings" ON public.site_settings FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view skills" ON public.skills FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view projects" ON public.projects FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view experience" ON public.experience FOR SELECT TO anon, authenticated USING (true);

-- Remove the former authenticated-user-wide policies.
DROP POLICY IF EXISTS "Admin can update site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Admin can modify skills" ON public.skills;
DROP POLICY IF EXISTS "Admin can modify projects" ON public.projects;
DROP POLICY IF EXISTS "Admin can modify experience" ON public.experience;
DROP POLICY IF EXISTS "Admin can read and delete messages" ON public.contact_messages;

-- Make the policy migration safe to re-apply.
DROP POLICY IF EXISTS "Public can view site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Public can view skills" ON public.skills;
DROP POLICY IF EXISTS "Public can view projects" ON public.projects;
DROP POLICY IF EXISTS "Public can view experience" ON public.experience;
DROP POLICY IF EXISTS "Public submit contact messages" ON public.contact_messages;
DROP POLICY IF EXISTS "Admins insert site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Admins update site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Admins delete site settings" ON public.site_settings;
DROP POLICY IF EXISTS "Admins insert skills" ON public.skills;
DROP POLICY IF EXISTS "Admins update skills" ON public.skills;
DROP POLICY IF EXISTS "Admins delete skills" ON public.skills;
DROP POLICY IF EXISTS "Admins insert projects" ON public.projects;
DROP POLICY IF EXISTS "Admins update projects" ON public.projects;
DROP POLICY IF EXISTS "Admins delete projects" ON public.projects;
DROP POLICY IF EXISTS "Admins insert experience" ON public.experience;
DROP POLICY IF EXISTS "Admins update experience" ON public.experience;
DROP POLICY IF EXISTS "Admins delete experience" ON public.experience;
DROP POLICY IF EXISTS "Admins read contact messages" ON public.contact_messages;
DROP POLICY IF EXISTS "Admins update contact messages" ON public.contact_messages;
DROP POLICY IF EXISTS "Admins delete contact messages" ON public.contact_messages;

CREATE POLICY "Public can view site settings" ON public.site_settings FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view skills" ON public.skills FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view projects" ON public.projects FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Public can view experience" ON public.experience FOR SELECT TO anon, authenticated USING (true);

-- Public visitors can read portfolio content; only explicitly provisioned
-- administrators can insert, update, or delete it.
CREATE POLICY "Admins insert site settings" ON public.site_settings
  FOR INSERT TO authenticated WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins update site settings" ON public.site_settings
  FOR UPDATE TO authenticated
  USING ((SELECT public.is_portfolio_admin()))
  WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins delete site settings" ON public.site_settings
  FOR DELETE TO authenticated USING ((SELECT public.is_portfolio_admin()));

CREATE POLICY "Admins insert skills" ON public.skills
  FOR INSERT TO authenticated WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins update skills" ON public.skills
  FOR UPDATE TO authenticated USING ((SELECT public.is_portfolio_admin()))
  WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins delete skills" ON public.skills
  FOR DELETE TO authenticated USING ((SELECT public.is_portfolio_admin()));

CREATE POLICY "Admins insert projects" ON public.projects
  FOR INSERT TO authenticated WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins update projects" ON public.projects
  FOR UPDATE TO authenticated USING ((SELECT public.is_portfolio_admin()))
  WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins delete projects" ON public.projects
  FOR DELETE TO authenticated USING ((SELECT public.is_portfolio_admin()));

CREATE POLICY "Admins insert experience" ON public.experience
  FOR INSERT TO authenticated WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins update experience" ON public.experience
  FOR UPDATE TO authenticated USING ((SELECT public.is_portfolio_admin()))
  WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins delete experience" ON public.experience
  FOR DELETE TO authenticated USING ((SELECT public.is_portfolio_admin()));

-- Public contact form submissions are limited to reasonable field lengths.
-- Only an explicitly provisioned admin can view or mutate messages.
CREATE POLICY "Public submit contact messages" ON public.contact_messages
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    length(trim(name)) BETWEEN 1 AND 120
    AND length(trim(email)) BETWEEN 3 AND 254
    AND length(trim(subject)) BETWEEN 1 AND 200
    AND length(trim(message)) BETWEEN 1 AND 10000
    AND is_read = FALSE
  );
CREATE POLICY "Admins read contact messages" ON public.contact_messages
  FOR SELECT TO authenticated USING ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins update contact messages" ON public.contact_messages
  FOR UPDATE TO authenticated
  USING ((SELECT public.is_portfolio_admin()))
  WITH CHECK ((SELECT public.is_portfolio_admin()));
CREATE POLICY "Admins delete contact messages" ON public.contact_messages
  FOR DELETE TO authenticated USING ((SELECT public.is_portfolio_admin()));


-- =========================================================================
-- INITIAL SEED DATA
-- =========================================================================

INSERT INTO public.site_settings (id, name, professional_title, bio, secondary_bio, email, location, linkedin, github)
VALUES (
  'primary',
  'GOWTHAM PANDIYAN',
  'DATA ANALYST',
  'Data Analyst based in Chennai, actively building data analytics pipelines, interactive Power BI intelligence dashboards, and optimized SQL data warehouses.',
  'Bridging rigorous data architecture with strategic business insights — transforming raw, multi-source records into structured star-schema warehouses, statistical predictive models, and high-impact visual decision platforms.',
  'gowthampandiyan7@gmail.com',
  'Tamil Nadu, India',
  'https://linkedin.com/in/gowtham-pandiyan',
  'https://github.com/gowthampandiyan'
) ON CONFLICT (id) DO NOTHING;
