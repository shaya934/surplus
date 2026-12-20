# Consultants Bay client portal

## Included
- `portal.html`: client sign-in, password reset, private claim dashboard.
- `config.js`: public Supabase URL and anon/publishable key placeholders.
- `supabase-schema.sql`: claim tables and row-level security policies.

## Required setup before clients can sign in
1. Create a Supabase project at https://supabase.com.
2. In Supabase SQL Editor, run `supabase-schema.sql`.
3. Copy the Project URL and anon/publishable key from Project Settings > API.
4. Replace the two placeholder values in `config.js`.
5. In Supabase Authentication > URL Configuration, add your production website URL to Site URL and Redirect URLs.
6. In Authentication settings, keep public sign-ups disabled. Create/invite each client from Authentication > Users only after verifying their identity and authorization.
7. Copy the invited user's UUID. Add their claim in Table Editor > claims, setting client_user_id to that UUID. Add status timeline entries in claim_updates.
8. Test with two separate client accounts and confirm each account sees only its own claim before inviting real clients.

## Security notes
- The browser key is the Supabase anon/publishable key only. Never place a service_role key, database password, or private secret in this repository.
- Row-level security limits each signed-in client to claims assigned to their own auth user ID.
- Staff claim administration is intentionally not exposed in this public website. Use Supabase's authenticated dashboard for now; a future staff admin interface should use a server-side function with staff authorization.
- Do not store Social Security numbers, bank account details, full legal documents, or other highly sensitive data in the portal until a proper security, privacy, retention, and legal review is complete.
- Claim statuses and timelines are informational and must be updated only from verified case information. Do not promise a recovery or payment date.

The portal is not operational until the Supabase project is configured and tested.
