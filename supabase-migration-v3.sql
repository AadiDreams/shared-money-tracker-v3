-- V3 application compatibility + additional hardening
-- Run after the initial schema and financial safeguards scripts.

-- Store the default rate for future deposits. Existing deposits retain
-- their own locked annual_rate_percent values.
alter table public.friends
  add column if not exists default_annual_rate_percent numeric(7,4) not null default 0
  check (default_annual_rate_percent >= 0 and default_annual_rate_percent <= 100);

-- Ensure new friend rows cannot be created with a rate outside the app's range.

-- Repayments must only be created through the validated FIFO RPC.
revoke insert, update, delete on public.repayments from anon, authenticated;
revoke insert, update, delete on public.repayment_allocations from anon, authenticated;

-- Withdrawal state changes must only use the admin review RPC.
revoke update, delete on public.withdrawal_requests from anon, authenticated;
revoke insert, update, delete on public.profiles from anon, authenticated;

-- Explicitly keep profiles readable only through the existing RLS policy.
grant select on public.profiles to authenticated;

-- Ensure the app can read allocation detail, but cannot write it directly.
grant select on public.repayment_allocations to authenticated;

-- Ensure authenticated users can call only the intended controlled operations.
revoke all on function public.admin_record_repayment(uuid, numeric, numeric, date, text) from public, anon;
grant execute on function public.admin_record_repayment(uuid, numeric, numeric, date, text) to authenticated;
revoke all on function public.admin_review_withdrawal(uuid, text, text) from public, anon;
grant execute on function public.admin_review_withdrawal(uuid, text, text) to authenticated;

-- Index for friend profile lookup and admin listing.
create index if not exists friends_owner_created_idx
  on public.friends(owner_id, created_at desc);

-- Verify current admin role is still present (this query returns your admin profile).
select id, email, role
from public.profiles
where role = 'admin';
