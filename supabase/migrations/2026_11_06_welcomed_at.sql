-- Make the welcome email actually fire.
--
-- Background: /api/account/me only sent the welcome email on the branch where
-- it INSERTED a new profile row. But the handle_new_user() trigger on
-- auth.users creates that row the instant the account exists, so by the time
-- the API route runs the row is always already there — the insert branch, and
-- the email with it, has been unreachable since Phase 11. Verified 2026-11-06
-- with a real end-to-end signup: profile created correctly, no welcome email.
--
-- Fix: track whether a profile has been welcomed, instead of inferring it from
-- "did I just create this row".
--
-- The backfill is deliberate: every existing profile is stamped as already
-- welcomed so nobody gets a retroactive "Welcome to MeetingFlash" on their
-- next page load. Only accounts created after this migration get the email.

alter table public.profiles
  add column if not exists welcomed_at timestamptz;

update public.profiles
  set welcomed_at = coalesce(created_at, now())
  where welcomed_at is null;
