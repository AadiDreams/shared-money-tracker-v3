# Shared Money Tracker V3

Static, mobile-friendly PWA frontend for Supabase Auth + PostgreSQL. Designed for GitHub Pages hosting.

## Files
- `index.html` — application UI and client logic
- `config.js` — Supabase project URL and public publishable key
- `manifest.webmanifest`, `sw.js` — PWA support
- `supabase-migration-v3.sql` — required database additions and hardening

## Before use
1. Run `supabase-migration-v3.sql` in the Supabase SQL Editor after the initial schema and financial safeguards scripts.
2. Confirm the query returns your admin profile and no SQL error.
3. Confirm your admin and friend Auth accounts exist and the friend record is linked.
4. Keep RLS enabled. Never put a Supabase secret/service-role key in the frontend.
5. Open `index.html` using a local static server (not `file://`) for testing.

## Local test
Run `python -m http.server 8000` from this folder, then open `http://localhost:8000`.

## GitHub Pages
Upload all files to the repository root, then enable Settings → Pages → Deploy from a branch → `main` → `/(root)`.

## Account setup
Friend Auth users must be created manually in Supabase Auth for this first version. The app lets the admin link an existing unlinked friend profile to a friend record.

## Financial rules
- Admin repayments are recorded only through `admin_record_repayment()` (FIFO).
- Interest is simple, daily, non-compounding, and uses the annual rate locked on each deposit.
- Interest payments are recorded separately from principal repayments.
- Withdrawal requests do not change the ledger. Admin approval/rejection/completion is a separate operation.

## Limitations and precautions
- This is a first V3 implementation. Test with a small set of dummy records before relying on it for real balances.
- This is a private record-keeping tool, not a bank/payment processor. Back up regularly.
- The app uses a CDN for Supabase JS and therefore requires internet access for authentication/database operations.
