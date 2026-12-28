# Debt Quest — GitHub + Supabase version

A playful, mobile-friendly debt tracker with username/password login, role-based access, real country-flag images, optional player icons, separate pages, balances, history, debt descriptions, and a calculator.

## Included

- `index.html` — complete front end and login/password-change screens.
- `config.js` — public Supabase project URL and anon/publishable key placeholders.
- `supabase/schema.sql` — database tables, Row Level Security policies, column grants, and realtime publication setup.
- `supabase/setup-users.sql` — links Eyyub, Tung, Uncle and Time to their Supabase Auth accounts; Eyyub is the only admin.
- `supabase/seed-screenshot-debts.sql` — optional five initial CNY transactions shown in the supplied screenshot.

## 1. Create the Supabase project

1. Create a project at [supabase.com](https://supabase.com/).
2. In **Authentication → Providers → Email**, enable Email/Password sign-in.
3. Disable public sign-ups. These are private accounts managed by you.
4. Turn off email confirmation (the username aliases below are not mailboxes).
5. In **SQL Editor**, run `supabase/schema.sql`.

## 2. Create the four Auth users

In **Authentication → Users → Add user**, create the four initial accounts using the email aliases shown. Users type only the username into the app.

| Username in app | Email to create in Supabase Auth | Initial password | Role |
|---|---|---|---|
| Eyyub | `eyyub@debtquest.local` | Set Eyyub’s initial password privately | Admin |
| Tung | `tung@debtquest.local` | Set Tung’s initial password privately | Member |
| Uncle | `uncle@debtquest.local` | Set Uncle’s initial password privately | Member |
| Time | `time@debtquest.local` | Set Time’s initial password privately | Member |

Create users with email auto-confirmed (or with confirmation disabled). Set each account’s temporary password to the value you chose privately; do not place any password in this repository. The app asks every account to change its temporary password on first sign-in.

## 3. Link accounts to player profiles

After all four Auth users exist, run `supabase/setup-users.sql` in the SQL Editor. It looks up the Auth UUIDs using the email aliases, creates profile rows, and assigns Eyyub the admin role. Check the final query: exactly one profile should have `role = admin`, and it must be Eyyub.

To add another person later:

1. Eyyub chooses a username (for example `alex`) and creates that Auth user in **Authentication → Users** with email `alex@debtquest.local` and a temporary password.
2. Copy that user's UUID from the Auth Users page.
3. Sign in as Eyyub, open **Players**, and use **Link a member account**. Enter their display name, the same login username, Auth UID, country and optional icon. The app creates their member profile.
4. Tell the new member their username and temporary password privately. They must change it at first sign-in.

The admin form links an already-created Auth account; it does not create passwords or Auth users in the browser. This avoids exposing Supabase's service-role key.

## 4. Connect this website to Supabase

Open `config.js` and replace the placeholders:

```js
window.DEBTQUEST_CONFIG = {
  supabaseUrl: "https://YOUR-PROJECT-REF.supabase.co",
  supabaseAnonKey: "YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY"
};
```

Find both values in **Supabase → Project Settings → API** (Project URL and anon/public/publishable key). The public anon/publishable key belongs in browser code; the `service_role` or secret key must NEVER be used in `config.js`, HTML, JavaScript, or GitHub.

## 5. Add the five starting transactions (optional)

If you want the exact five transactions from the screenshot, run `supabase/seed-screenshot-debts.sql` after `setup-users.sql`. Run it once only. If you already have the debts in another database, skip this file and import your real records instead.

## 6. Publish with GitHub Pages

1. Create a GitHub repository. For the simplest free Pages setup, make it public.
2. Upload the contents of this folder to the repository root (not the ZIP itself).
3. Open **Settings → Pages**.
4. Under **Build and deployment**, choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
5. Open the published Pages URL. Log in as Eyyub, change the temporary password, then test each member account.

GitHub Pages serves a public static website. The app's data remains protected by Supabase Auth and RLS, not by GitHub. Anyone can download the front-end source and see the Supabase project URL/public key; that is expected. RLS protects the data. Never store real passwords or secret keys in this repository.

## Permissions and security model

- **Eyyub / admin:** sees every profile and debt; can link member profiles and add, edit, mark paid/unpaid, or delete debts.
- **Members:** can read only debts where their Auth UID is the debtor or creditor. They can change only their own country flag and optional icon. They cannot change their name, username, role, or any debt record.
- **Database enforcement:** the RLS policies and narrow SQL column grants enforce these permissions even if someone edits the browser code or makes direct API calls. Hiding buttons is only a usability measure.
- **Password changes:** temporary accounts are flagged for a required password change after first login. Password changes are handled by Supabase Auth.
- **Realtime:** the SQL adds `debts` and `profiles` to `supabase_realtime` if the standard publication exists. If realtime events are unavailable, the pages still fetch data on sign-in and after each change; enable those two tables under Supabase Database → Replication.

## Important notes

- All transaction data is stored in Supabase, not browser `localStorage`.
- Currency totals are kept separate; CNY, USD, AZN and other currencies are never added together.
- Country flags are real flag images loaded from FlagCDN with a jsDelivr fallback, not regional-indicator emoji glyphs.
- Never commit passwords, service-role keys, or other secrets to this repository. The app itself does not store passwords in source code.
- The supplied starting screenshot is reflected in `seed-screenshot-debts.sql`. The app cannot automatically read data from another person's browser localStorage; export/import any additional historical records separately.
