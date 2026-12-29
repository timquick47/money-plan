-- Money Plan sync: one private row per signed-in account.
-- Run once in the Supabase SQL editor for project fbwxysuietizihfhsiqo.
-- Signed-out visitors get no access at all: there is no public/anon policy.
-- Each signed-in person can only read and write their own row.

create table if not exists public.money_plans (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.money_plans enable row level security;

drop policy if exists "money_plans_select_own" on public.money_plans;
create policy "money_plans_select_own"
  on public.money_plans for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "money_plans_insert_own" on public.money_plans;
create policy "money_plans_insert_own"
  on public.money_plans for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "money_plans_update_own" on public.money_plans;
create policy "money_plans_update_own"
  on public.money_plans for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "money_plans_delete_own" on public.money_plans;
create policy "money_plans_delete_own"
  on public.money_plans for delete
  to authenticated
  using (auth.uid() = user_id);

-- No grants to anon. Authenticated access is still filtered by the
-- policies above, so one account can never read another account's plan.
revoke all on public.money_plans from anon;
grant select, insert, update, delete on public.money_plans to authenticated;
