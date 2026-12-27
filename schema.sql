-- BABA COLD DRINKS & JUICE CENTER — Supabase setup
-- Run this entire file in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create or replace function public.is_baba_admin()
returns boolean language sql stable as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false);
$$;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_kn text default '',
  name_hi text default '',
  desc_en text default '',
  price numeric(10,2) not null default 20 check (price >= 0),
  image_url text,
  is_available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.shop_settings (
  id integer primary key default 1 check (id = 1),
  upi_id text default '',
  payment_link text default '',
  shop_phone text default '',
  updated_at timestamptz not null default now()
);
insert into public.shop_settings(id) values (1) on conflict (id) do nothing;

create table if not exists public.bills (
  id uuid primary key default gen_random_uuid(),
  bill_no text not null unique,
  customer_name text not null,
  items jsonb not null,
  total numeric(10,2) not null check (total >= 0),
  payment_method text not null default 'Cash',
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.shop_settings enable row level security;
alter table public.bills enable row level security;

drop policy if exists "Public can view available products" on public.products;
create policy "Public can view available products" on public.products for select using (is_available = true or public.is_baba_admin());
drop policy if exists "Admin manages products" on public.products;
create policy "Admin manages products" on public.products for all using (public.is_baba_admin()) with check (public.is_baba_admin());

drop policy if exists "Public can read shop payment settings" on public.shop_settings;
create policy "Public can read shop payment settings" on public.shop_settings for select using (true);
drop policy if exists "Admin manages shop settings" on public.shop_settings;
create policy "Admin manages shop settings" on public.shop_settings for all using (public.is_baba_admin()) with check (public.is_baba_admin());

drop policy if exists "Admin manages bills" on public.bills;
create policy "Admin manages bills" on public.bills for all using (public.is_baba_admin()) with check (public.is_baba_admin());

-- Product photos: public can view; only admin can upload/update/delete.
insert into storage.buckets(id,name,public) values ('product-images','product-images',true)
on conflict (id) do update set public = true;
drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images" on storage.objects for select using (bucket_id = 'product-images');
drop policy if exists "Admin uploads product images" on storage.objects;
create policy "Admin uploads product images" on storage.objects for insert with check (bucket_id = 'product-images' and public.is_baba_admin());
drop policy if exists "Admin updates product images" on storage.objects;
create policy "Admin updates product images" on storage.objects for update using (bucket_id = 'product-images' and public.is_baba_admin()) with check (bucket_id = 'product-images' and public.is_baba_admin());
drop policy if exists "Admin deletes product images" on storage.objects;
create policy "Admin deletes product images" on storage.objects for delete using (bucket_id = 'product-images' and public.is_baba_admin());

-- Create the admin user first in Authentication > Users, then run:
-- update auth.users
-- set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
-- where email = 'YOUR_ADMIN_EMAIL';
-- Sign out and sign back in after setting the role.
