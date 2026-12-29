-- LINKORA canonical marketplace database (safe additive setup)
-- Creates linkora_-prefixed tables and a private photo bucket. Existing public tables are NOT modified or deleted.
create extension if not exists pgcrypto;

create table if not exists public.linkora_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.linkora_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.linkora_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  amount numeric(10,2) not null default 100 check (amount >= 0),
  currency text not null default 'INR',
  status text not null default 'pending' check (status in ('pending','active','expired','cancelled')),
  start_at timestamptz,
  expires_at timestamptz,
  grace_until timestamptz,
  payment_reference text,
  verified_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  constraint linkora_membership_dates check (expires_at is null or start_at is null or expires_at > start_at)
);
create index if not exists linkora_memberships_user_idx on public.linkora_memberships(user_id, created_at desc);
create table if not exists public.linkora_products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 120),
  price numeric(12,2) not null check (price >= 0),
  category text not null,
  location text not null default 'India',
  description text not null default '',
  whatsapp text not null,
  photo_path text,
  status text not null default 'pending' check (status in ('pending','published','rejected','hidden','removed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists linkora_products_public_idx on public.linkora_products(status, created_at desc);
create index if not exists linkora_products_seller_idx on public.linkora_products(seller_id, created_at desc);
create table if not exists public.linkora_complaints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  product_id uuid references public.linkora_products(id) on delete set null,
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open','in_review','resolved','closed')),
  created_at timestamptz not null default now()
);
create table if not exists public.linkora_membership_payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  membership_id uuid references public.linkora_memberships(id) on delete set null,
  amount numeric(10,2) not null default 100 check (amount >= 0),
  currency text not null default 'INR',
  provider text,
  provider_order_id text,
  provider_payment_id text,
  status text not null default 'pending' check (status in ('pending','paid','failed','refunded')),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

insert into public.linkora_categories(name) values
('Mobiles'),('Vehicles'),('Electronics'),('Furniture'),('Fashion'),('Fruits'),('Vegetables'),('Kitchen Items'),('Groceries'),('Wholesale'),('Services'),('Other')
on conflict (name) do nothing;

create or replace function public.linkora_has_active_membership(p_user uuid)
returns boolean language sql stable security definer set search_path=public as $$
  select exists (
    select 1 from public.linkora_memberships m
    where m.user_id=p_user and m.status='active'
      and m.start_at is not null and m.expires_at is not null
      and now() <= coalesce(m.grace_until, m.expires_at + interval '14 days')
  );
$$;
revoke all on function public.linkora_has_active_membership(uuid) from public;
grant execute on function public.linkora_has_active_membership(uuid) to anon, authenticated;

alter table public.linkora_profiles enable row level security;
alter table public.linkora_categories enable row level security;
alter table public.linkora_memberships enable row level security;
alter table public.linkora_products enable row level security;
alter table public.linkora_complaints enable row level security;
alter table public.linkora_membership_payments enable row level security;

drop policy if exists "linkora categories public read" on public.linkora_categories;
create policy "linkora categories public read" on public.linkora_categories for select to anon, authenticated using (active=true);
drop policy if exists "linkora public published products" on public.linkora_products;
create policy "linkora public published products" on public.linkora_products for select to anon, authenticated using (status='published' or seller_id=auth.uid());
drop policy if exists "linkora seller insert products" on public.linkora_products;
create policy "linkora seller insert products" on public.linkora_products for insert to authenticated with check (seller_id=auth.uid() and public.linkora_has_active_membership(auth.uid()));
-- No seller UPDATE policy: sellers cannot self-publish by changing status. Admin moderation is required.
drop policy if exists "linkora seller delete own products" on public.linkora_products;
create policy "linkora seller delete own products" on public.linkora_products for delete to authenticated using (seller_id=auth.uid());

drop policy if exists "linkora own profile read" on public.linkora_profiles;
create policy "linkora own profile read" on public.linkora_profiles for select to authenticated using (user_id=auth.uid());
drop policy if exists "linkora own profile insert" on public.linkora_profiles;
create policy "linkora own profile insert" on public.linkora_profiles for insert to authenticated with check (user_id=auth.uid());
drop policy if exists "linkora own profile update" on public.linkora_profiles;
create policy "linkora own profile update" on public.linkora_profiles for update to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());

drop policy if exists "linkora own memberships read" on public.linkora_memberships;
create policy "linkora own memberships read" on public.linkora_memberships for select to authenticated using (user_id=auth.uid());
-- Deliberately no client insert/update policy for memberships or payments: only trusted server/admin verification may activate paid access.
drop policy if exists "linkora complaint insert" on public.linkora_complaints;
create policy "linkora complaint insert" on public.linkora_complaints for insert to anon, authenticated with check (user_id is null or user_id=auth.uid());
drop policy if exists "linkora own complaints read" on public.linkora_complaints;
create policy "linkora own complaints read" on public.linkora_complaints for select to authenticated using (user_id=auth.uid());
drop policy if exists "linkora own payment read" on public.linkora_membership_payments;
create policy "linkora own payment read" on public.linkora_membership_payments for select to authenticated using (user_id=auth.uid());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('linkora-product-photos','linkora-product-photos',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=5242880, allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "linkora public view product photos" on storage.objects;
create policy "linkora public view product photos" on storage.objects for select to anon, authenticated using (bucket_id='linkora-product-photos');
drop policy if exists "linkora sellers upload own product photos" on storage.objects;
create policy "linkora sellers upload own product photos" on storage.objects for insert to authenticated with check (bucket_id='linkora-product-photos' and (storage.foldername(name))[1]=auth.uid()::text and public.linkora_has_active_membership(auth.uid()));
drop policy if exists "linkora sellers update own product photos" on storage.objects;
create policy "linkora sellers update own product photos" on storage.objects for update to authenticated using (bucket_id='linkora-product-photos' and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='linkora-product-photos' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "linkora sellers delete own product photos" on storage.objects;
create policy "linkora sellers delete own product photos" on storage.objects for delete to authenticated using (bucket_id='linkora-product-photos' and (storage.foldername(name))[1]=auth.uid()::text);

-- Authenticated users can create their own profile record after OTP sign-in.
create or replace function public.linkora_create_profile()
returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into public.linkora_profiles(user_id, phone) values (new.id, new.phone)
  on conflict (user_id) do update set phone=excluded.phone, updated_at=now();
  return new;
end; $$;
drop trigger if exists linkora_auth_user_profile on auth.users;
create trigger linkora_auth_user_profile after insert or update of phone on auth.users
for each row execute function public.linkora_create_profile();

-- Supabase Dashboard > Project Settings > API: ensure public schema tables are exposed via Data API.
-- IMPORTANT: Membership activation is intentionally server/admin-only. Do not activate by editing browser data.

-- Explicit API privileges; row-level security above remains the actual access control.
grant usage on schema public to anon, authenticated;
grant select on public.linkora_categories to anon, authenticated;
grant select on public.linkora_products to anon, authenticated;
grant insert, delete on public.linkora_products to authenticated;
grant select, insert, update on public.linkora_profiles to authenticated;
grant select on public.linkora_memberships to authenticated;
grant insert, select on public.linkora_complaints to anon, authenticated;
grant select on public.linkora_membership_payments to authenticated;
