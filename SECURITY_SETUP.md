# Full-stack deployment and security setup

The portfolio now runs as a Node.js web service (Render blueprint) instead of a GitHub Pages static site. The existing React interface is served by Express, and the Gemini API key remains server-side.

## 1. Apply the Supabase RLS migration

1. Open your Supabase project and go to **SQL Editor**.
2. Run the complete file `supabase/migrations/202612020001_admin_rls.sql`.
3. Confirm that `portfolio_admins` exists and that the `is_portfolio_admin()` function is available.

The migration removes the previous policy that treated every authenticated Supabase user as an administrator. Public visitors can still read portfolio content and submit bounded contact messages. Only users explicitly listed in `portfolio_admins` can modify portfolio records or read contact messages.

## 2. Create the administrator account

1. In Supabase, open **Authentication → Users** and create the administrator account using your own email address and a strong, unique password. Confirm the email address.
2. Copy the user's UUID from the Users table.
3. In the Supabase SQL Editor, run this query, replacing the email with the exact administrator email:

```sql
INSERT INTO public.portfolio_admins (user_id)
SELECT id FROM auth.users
WHERE lower(email) = lower('YOUR_ADMIN_EMAIL')
ON CONFLICT (user_id) DO NOTHING;
```

Only add trusted administrators. Never add a service-role key to a `VITE_*` variable or to frontend code.

## 3. Configure Supabase Auth URLs

In **Authentication → URL Configuration**:
- Set the Site URL to your Render service URL.
- Add the exact production URL plus `/admin` to Redirect URLs.
- Add your local development URL plus `/admin` if you use local testing.

Password recovery is handled by Supabase email. The application no longer accepts locally generated OTPs or demo passwords.

## 4. Deploy the full-stack service

1. Sign in to Render and choose **New → Blueprint**.
2. Connect `gowthampandiyank/Gowtham-Pandiyan` and select the repository's `render.yaml`.
3. Create the service and wait for the build/deploy to complete. The blueprint selects Render's free instance; it may spin down when idle and take longer to wake. Upgrade only if you need an always-on service.
4. In the Render service's Environment settings, provide:
   - `VITE_SUPABASE_URL`: your Supabase project URL
   - `VITE_SUPABASE_ANON_KEY`: your Supabase publishable/anon key
   - `GEMINI_API_KEY`: your Gemini API key (server-only)
   - `RESEND_API_KEY`: an API key from your Resend account (server-only)
   - `CONTACT_NOTIFICATION_EMAIL`: the inbox that should receive new inquiry alerts (defaults to `gowthampandiyan7@gmail.com` in the Render blueprint)
   - `CONTACT_FROM_EMAIL`: a sender address on a domain verified in Resend, for example `Portfolio <notifications@yourdomain.com>`
   - `APP_URL`: your actual Render service URL, without a trailing slash
5. Trigger a redeploy after adding environment variables.

The Supabase anon key is designed to be public. RLS is the security boundary. Never configure `SUPABASE_SERVICE_ROLE_KEY` in the browser or any `VITE_*` variable.

## 5. Enable inquiry email notifications

1. Create a Resend account and add/verify a domain you control.
2. Create an API key in Resend.
3. In Render → your service → Environment, set `RESEND_API_KEY` and `CONTACT_FROM_EMAIL` using the verified sender address. Set `CONTACT_NOTIFICATION_EMAIL` to the inbox where you want new inquiries delivered.
4. Save the environment changes and redeploy. Submit a test inquiry through the live Contact form and check the destination inbox (including spam).

The form stores the inquiry in Supabase first, then requests a server-side email notification. If the email provider is temporarily unavailable, the inquiry remains saved in Supabase. The API key and sender settings are never sent to the browser.

## 6. Verify before using the admin console

- Open the public portfolio and verify that projects, skills, experience, and settings still load.
- Submit a test contact message and confirm it appears in the admin console.
- Sign in with the provisioned admin account and verify portfolio updates work.
- Create a separate ordinary Supabase user and confirm it cannot read contact messages or modify portfolio data.
- Confirm password recovery arrives by email.
- Check `/api/health` on the deployed service.

Until the migration is applied, admin login intentionally fails closed because the role-check RPC will not be available. No Supabase database migration or Render deployment is performed by a GitHub source commit alone.
