# Debt Quest — Local Login Edition

A playful debt tracker with a manual username/password login, player profiles, real country flags, debt records, balances, history and calculator. It runs as a static website on GitHub Pages.

## Login accounts

The starter accounts are configured in `users.js`:

| Username | Password | Role |
|---|---|---|
| `eyyub` | `Ayyub2009` | Admin |
| `tung` | `tung123` | Member |
| `uncle` | `uncle123` | Member |
| `time` | `time123` | Member |

To change names, usernames or passwords, edit `users.js`, save it, and upload the updated file to GitHub. Keep usernames lowercase. The admin can also add member accounts from the Players page; those extra accounts are saved in that browser.

## Publish on GitHub Pages

1. Upload `index.html`, `users.js`, and `.nojekyll` to the repository root.
2. In GitHub, open **Settings → Pages**.
3. Choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
4. Open the published website and sign in.

## Important limitations

- This is a **local convenience login**, not secure authentication. The passwords in `users.js` are visible to anyone who can view the website source. Do not use sensitive or reused passwords.
- Debt records, player profiles and accounts added through the Players page are stored in the browser's `localStorage`. They are available only in that browser on that device. They do not automatically sync to other devices or browsers.
- Clearing browser data can erase the locally stored records. Export or back up the browser data before clearing site data.
- All users can view the shared local debt board after signing in. Only the admin account can add, edit, mark paid or delete debts, and manage players.
- The flag images are loaded from public image CDNs, so an internet connection is needed for country flags.

## Files

- `index.html` — the complete Debt Quest app.
- `users.js` — editable starter usernames, passwords, display names and roles.
- `.nojekyll` — GitHub Pages helper file.
