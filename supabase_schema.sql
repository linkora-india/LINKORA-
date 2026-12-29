-- LINKORA database starter schema.
-- Review and run only after opening the correct Supabase project.
-- This creates tables; it does not configure payment processing.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  start_date timestamptz not null default now(),
  expiry_date timestamptz not null,
  status text not null default 'pending' check (status in ('pending','active','expired')),
  payment_reference text,
  created_at timestamptz not null default now()
);

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  price numeric(12,2) not null check (price >= 0),
  category text not null,
  location text not null,
  description text,
  created_at timestamptz not null default now(),
  is_reported boolean not null default false
);

create table if not exists public.listing_media (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings(id) on delete cascade,
  storage_path text not null,
  media_type text not null check (media_type in ('image','video')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.memberships enable row level security;
alter table public.listings enable row level security;
alter table public.listing_media enable row level security;

-- Policies are intentionally not added in this starter.
-- Secure policies must be designed before enabling public access or connecting the app.
