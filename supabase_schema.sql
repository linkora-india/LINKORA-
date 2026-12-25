-- Starter only. Configure and test in Supabase before use.
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid,
  title text not null,
  description text,
  price numeric,
  category text,
  created_at timestamptz default now()
);
