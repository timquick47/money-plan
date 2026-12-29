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

## One-time setup (done Dec 29, 2026)

1. `supabase.sql` was run in the Supabase dashboard SQL editor
   (money_plans table + row-level security).
2. Authentication > URL Configuration: Site URL and Redirect URL are both
   `https://timquick47.github.io/money-plan/`.
3. The publishable (anon) key is in `index.html`. It is public by design;
   row-level security is what keeps each plan private. Never add a
   service-role or secret key to this public repository.
4. Sign-in methods: magic link (browser), email + password, and create account with password (home-screen app).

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

## Password sign-in (home-screen app)

On iOS a magic link opens Safari, whose storage is separate from the
home-screen app. Email-code sign-in was removed Dec 29, 2026 because
Supabase's free plan locks email templates without custom SMTP or Pro,
so code emails would contain only a link.

Instead: sign in once with the magic link in the browser, then under
More > Sync my plan set a password (at least 8 characters;
`PUT /auth/v1/user`). In the home-screen app, sign in with email +
password (`POST /auth/v1/token?grant_type=password`). Same account,
same synced plan. Passwords are sent only to Supabase over HTTPS and
are never stored by the app.

Forgot the password? Use "Email me a sign-in link" in the browser,
sign in with the link, then set a new password the same way.
Do not share sign-in links: anyone with one can sign in as that account.

## Create account with password

Signed-out Sync card also offers "Create account with password"
(`POST /auth/v1/signup?redirect_to=...`, email + password, min 8).
If Supabase returns a session the app signs in immediately; if email
confirmation is required it says to check email, then sign in with the
password. Signing up with an email that already has an account does not
create a second account: Supabase may return an obfuscated user with no
identities and no session, and the app says the account may already
exist and points to the browser sign-in link + set-password route.
