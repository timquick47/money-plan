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
4. Email sign-in (magic link) is the sign-in method.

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

## Email code sign-in (home-screen app)

On iOS a magic link opens Safari, whose storage is separate from the
home-screen app, so the app also offers a 6-digit code: More > Sync my
plan > enter email > "Email me a code" > type the code > "Sign in with
code". The code is verified with `POST /auth/v1/verify`
`{type:'email', email, token}` (fallback `type:'magiclink'`).

The email only contains a code if the Supabase email templates include
`{{ .Token }}`. In Authentication > Email Templates, set BOTH the
"Magic link or OTP" template and the "Confirm sign up" template to
include the code as well as the link, for example:

```html
<h2>Sign in to Money Plan</h2>
<p>Your 6-digit sign-in code is:</p>
<p style="font-size:28px;letter-spacing:4px"><b>{{ .Token }}</b></p>
<p>Type that code in Money Plan under More &gt; Sync my plan. This is
the way to sign in from the home-screen app.</p>
<p>Or tap this link to sign in in your browser:</p>
<p><a href="{{ .ConfirmationURL }}">Sign in to Money Plan</a></p>
<p>The code and link expire after about an hour, and asking for a new
one replaces the old one. If you did not ask to sign in, ignore this
email. Nobody else can see your plan.</p>
```

Without that template change the email contains only a link and the
code option cannot work. Do not share codes or links: anyone with one
can sign in as that account.
