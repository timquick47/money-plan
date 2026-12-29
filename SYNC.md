# Money Plan sync setup

Project: Supabase `money-plan` (ref `fbwxysuietizihfhsiqo`, Canada Central).
App: https://timquick47.github.io/money-plan/

## Privacy model

- Signed out: the plan saves only in that device's browser storage
  (`money-plan-v1`). Sharing the app link shares the app, not anyone's data.
  Each person who opens the link gets their own local plan on their phone.
- Signed in: the plan also saves to that person's own Supabase account row.
  Row-level security (`supabase.sql`) lets each account read/write only its
  own row. There is no shared or default account and no public read policy,
  so nobody sees Tim's data without signing in as Tim.
- The publishable/anon key in `index.html` is public by design. Never put a
  service-role or secret key in this public repository.

## One-time setup still needed

1. Run `supabase.sql` in the Supabase dashboard SQL editor.
2. Authentication > URL Configuration:
   - Site URL: `https://timquick47.github.io/money-plan/`
   - Redirect URL: `https://timquick47.github.io/money-plan/`
3. Project Settings > API Keys: copy the publishable (anon) key and replace
   `__SUPABASE_ANON_KEY__` in `index.html`. Do not use the service-role key.
4. Optional but recommended: Authentication > Providers > Email: keep email
   sign-in on. Magic links work with the default confirmation flow.

## First sign-in (preserves the phone plan)

Keep the backup file saved before setup. On the phone, open Money plan >
More > Sync my plan, enter Tim's email, tap the emailed sign-in link.
The app uploads the existing local plan if the account has no cloud row yet.
If a newer cloud copy exists, the app loads it and offers undo. Local
storage and backup export/import keep working offline either way.

## How Q reads the synced data

Q needs Tim's authenticated session (for example Tim signs in in the browser
Q controls) or a credential Tim stores in the Secure Vault for this purpose.
With a user access token, read:
`GET https://fbwxysuietizihfhsiqo.supabase.co/rest/v1/money_plans?select=data,updated_at`
with `apikey: <publishable key>` and `Authorization: Bearer <user token>`.
RLS returns only Tim's row. Do not use or expose the service-role key.
