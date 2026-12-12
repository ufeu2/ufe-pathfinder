# UFE Pathfinder – database & backend setup

GitHub Pages only hosts static files, so the "backend" is a free **Supabase** project (Postgres database + automatic API).
The site sends data straight to it; no server code to maintain.

## What is saved
When someone presses **Start**: name, school, phone, email, home area, language (row is created, so you keep leads who quit midway).
When they finish: their 10 answers, top major, top-5 results with percentages, and the finish time.

## Setup (≈5 minutes)
1. Create a free project at https://supabase.com.
2. **SQL Editor → New query** → paste all of `backend/schema.sql` → **Run**.
3. **Project Settings → API**: copy the **Project URL** and the **anon public** key.
4. Paste them into `config.js` (site root).
5. Commit and push to GitHub; GitHub Pages serves the site. Done.

## Seeing / exporting the data
Supabase → **Table Editor → quiz_submissions** (or the `quiz_overview` view) → **Export to CSV**.
Only you can see it (you log into Supabase); visitors cannot read anything.

## Security notes
- The anon key in `config.js` is meant to be public. Row-Level Security allows it to **insert only**; it cannot read, change or delete rows.
- Never put the `service_role` key in the site.
- Anyone could still spam the form. If that happens, enable CAPTCHA/rate limits in Supabase or add a Cloudflare Turnstile check.
- Phone/email are personal data: keep Supabase access limited to staff and mention data collection in your privacy notice.
- If the connection fails, the browser keeps the data and retries automatically on the next visit.
