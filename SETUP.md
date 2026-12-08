# NAZAS FUGUS — GitHub Pages + Supabase setup

This is a static-site conversion of the supplied WordPress theme and membership plugin. It keeps the green/white/gold visual identity and rebuilds the main membership workflow without PHP or WordPress hosting.

## Included
- `index.html` — public website, registration, login, member portal, admin area and verification form.
- `styles.css` — responsive green, white and gold design.
- `app.js` — Supabase authentication and database integration.
- `supabase-schema.sql` — database tables, row-level security policies and public QR verification function.

## Part A — Create the Supabase backend
1. Open https://supabase.com/ and create a free account/project.
2. Create a project named `nazas-fugus`. Save the database password somewhere private.
3. In the project dashboard, open **SQL Editor** → **New query**.
4. Copy all of `supabase-schema.sql` into the editor and click **Run**.
5. Open **Project Settings** → **API** (or **Data API / API Keys**, depending on dashboard version). Copy the Project URL and the public `anon` / `publishable` key. Never copy or publish the `service_role` / `secret` key.
6. Open `app.js`. Replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY` with the values you copied. Keep the quotes.
7. In Supabase **Authentication → URL Configuration**, add your future GitHub Pages URL to **Site URL** and **Redirect URLs**. For example: `https://YOUR-GITHUB-USERNAME.github.io/NAZAS-FUGUS/`. You can update this after deployment.
8. For a simple first test, check **Authentication → Providers → Email**. Email/password should be enabled. Email confirmation may be enabled; if so, applicants must confirm their email before signing in. Configure SMTP before public launch if you want reliable email delivery.

## Part B — Put the website on GitHub
1. Sign in at https://github.com/.
2. Create a new **public** repository named `NAZAS-FUGUS` (or another name you prefer).
3. Upload `index.html`, `styles.css`, `app.js`, and optionally this documentation. Do not upload passwords, secret keys, or database credentials.
4. Open repository **Settings → Pages**.
5. Under **Build and deployment**, choose **Deploy from a branch**.
6. Select branch `main` and folder `/ (root)`, then **Save**.
7. Wait for GitHub Pages to publish. Your URL will look like `https://YOUR-GITHUB-USERNAME.github.io/NAZAS-FUGUS/`.
8. Return to Supabase Authentication → URL Configuration and add the exact published URL to allowed redirect URLs.

## Part C — Make the President account an administrator
1. Use the website membership form to create the President's account with an email the President controls. Confirm the email if required.
2. In Supabase open **Authentication → Users** and copy that account's User UID.
3. Open SQL Editor and run the following, replacing the example UUID:

```sql
insert into public.user_roles (user_id, role)
values ('PASTE-THE-PRESIDENT-USER-UUID-HERE', 'president');
```

4. The President signs in on the website. The admin section should then show pending applications and the publishing form.
5. Give the President role only to the serving President. Do not make every member an administrator.

## Part D — Test before public launch
Use dummy accounts first:
1. Register a test member with a unique email, matric number and phone.
2. Confirm the email if required, then sign in. The application should show `pending`.
3. Sign in as the President and approve the test application.
4. Sign back in as the test member. A membership number and digital card should appear.
5. Test the QR code and manual verification form.
6. Publish a sample announcement and event.
7. Test the site on a phone and desktop.

## Important limitations and safety
- GitHub Pages serves static frontend files; Supabase provides the backend. This is not a WordPress installation, and WordPress PHP plugins/themes cannot run on GitHub Pages.
- This conversion recreates the workflows in the supplied starter plugin; it does not import existing WordPress users or database records.
- The supplied WordPress plugin only checked eligibility manually. This conversion does not connect to FUGUS student records either.
- The original WordPress files did not include passport/document upload, executive profile management, per-session executive records, or full planned-versus-actual accounting. Those are not included in this first conversion.
- Budget records in this version are simple public amount entries. Do not publish confidential financial or personal data.
- QR images are generated through QuickChart, an external image service. QR verification exposes only the member name, membership number and department for an approved member.
- The public Supabase key is intended for browser use only when Row Level Security is enabled. Never place a Supabase `service_role` key or database password in `app.js` or GitHub.
- Before real membership collection, test RLS policies carefully, configure email delivery, use strong passwords, and have the association approve its privacy notice and data-retention process.
