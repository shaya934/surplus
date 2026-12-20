-- Consultants Bay client claim portal
-- Run this in Supabase SQL Editor. Review with your attorney/security professional before production use.
create extension if not exists pgcrypto;

create table if not exists public.claims (
  id uuid primary key default gen_random_uuid(),
  client_user_id uuid not null references auth.users(id) on delete cascade,
  display_title text not null default 'Surplus-fund claim',
  reference_code text unique,
  status text not null default 'Claim received'
    check (status in ('Claim received','Documents under review','Attorney review','Claim filed','Awaiting distribution','Funds recovered')),
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.claim_updates (
  id uuid primary key default gen_random_uuid(),
  claim_id uuid not null references public.claims(id) on delete cascade,
  title text not null,
  message text,
  created_at timestamptz not null default now()
);

alter table public.claims enable row level security;
alter table public.claim_updates enable row level security;

-- Re-runnable policy setup: remove existing versions before recreating.
drop policy if exists "Clients read their own claims" on public.claims;
drop policy if exists "Clients read updates for their claims" on public.claim_updates;

-- Clients can only read claims assigned to their authenticated account.
create policy "Clients read their own claims"
on public.claims for select to authenticated
using (client_user_id = auth.uid());

-- Clients can only read updates attached to their own claims.
create policy "Clients read updates for their claims"
on public.claim_updates for select to authenticated
using (exists (
  select 1 from public.claims c
  where c.id = claim_updates.claim_id and c.client_user_id = auth.uid()
));

-- No client insert/update/delete policies are provided. Staff changes are made
-- by an authorized backend or Supabase dashboard, never with a service key in browser code.
grant select on public.claims, public.claim_updates to authenticated;
revoke all on public.claims, public.claim_updates from anon;

-- Create each client in Supabase Authentication > Users (invite by email).
-- Then add a claim row with that user's UUID in client_user_id.
-- Add timeline notes in claim_updates. Update claims.status as the case progresses.
