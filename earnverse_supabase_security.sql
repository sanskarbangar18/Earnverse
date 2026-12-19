-- ============================================================
-- EARNVERSE: Row Level Security (RLS) for your EXISTING tables
-- ============================================================
-- HOW TO RUN:
-- 1. Open your Supabase project dashboard.
-- 2. Click "SQL Editor" in the left menu, then "New query".
-- 3. Paste this whole file and click "Run".
-- 4. It is safe to run more than once.
--
-- WHAT IT DOES:
-- - Turns on Row Level Security (RLS) for the 4 tables.
-- - Lets a logged-in user READ only their own rows (user_id = their login id).
-- - Creates NO insert, update or delete policies for users.
--   That means the browser can never change wallet balances or
--   create transactions. Only server-side code (with the service role,
--   which must never go in the website) can do that.
--
-- It does NOT rename or delete any columns or data.
-- ============================================================

alter table public.user_profiles   enable row level security;
alter table public.wallets         enable row level security;
alter table public.transactions    enable row level security;
alter table public.task_completions enable row level security;

-- user_profiles: read own profile only
drop policy if exists "profiles_select_own" on public.user_profiles;
create policy "profiles_select_own"
  on public.user_profiles
  for select
  to authenticated
  using (user_id = auth.uid());

-- wallets: read own wallet only (no client writes)
drop policy if exists "wallets_select_own" on public.wallets;
create policy "wallets_select_own"
  on public.wallets
  for select
  to authenticated
  using (user_id = auth.uid());

-- transactions: read own rows only (no client writes)
drop policy if exists "transactions_select_own" on public.transactions;
create policy "transactions_select_own"
  on public.transactions
  for select
  to authenticated
  using (user_id = auth.uid());

-- task_completions: read own rows only (no client writes)
drop policy if exists "task_completions_select_own" on public.task_completions;
create policy "task_completions_select_own"
  on public.task_completions
  for select
  to authenticated
  using (user_id = auth.uid());

-- ============================================================
-- CHECKS (read-only). Run these separately to confirm the setup.
-- ============================================================

-- 1) RLS should show TRUE for all four tables:
-- select tablename, rowsecurity
--   from pg_tables
--  where schemaname = 'public'
--    and tablename in ('user_profiles','wallets','transactions','task_completions');

-- 2) Only the select policies above should be listed.
--    If you see any other policy (for example one that says "allow all"),
--    it weakens security. Review it in Authentication > Policies before keeping it.
-- select tablename, policyname, cmd, roles
--   from pg_policies
--  where schemaname = 'public'
--    and tablename in ('user_profiles','wallets','transactions','task_completions');

-- 3) Signup trigger check: after you sign up a test user, this should show
--    one profile row and one wallet row for that user (values may be zero).
-- select * from public.user_profiles order by 1 desc limit 5;
-- select * from public.wallets order by 1 desc limit 5;
