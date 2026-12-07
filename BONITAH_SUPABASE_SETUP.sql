-- Bonitah Beauty: promotions and public social profile settings
-- Run once in Supabase Dashboard > SQL Editor.
create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  discount_label text,
  cta_text text not null default 'Book on WhatsApp',
  is_active boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  constraint promotions_date_order check (starts_at is null or ends_at is null or ends_at > starts_at)
);
create table if not exists public.site_settings (
  key text primary key check (key in ('instagram_url','facebook_url','tiktok_url')),
  value text not null,
  updated_at timestamptz not null default now()
);
alter table public.promotions enable row level security;
alter table public.site_settings enable row level security;
drop policy if exists "Public can read active current promotions" on public.promotions;
create policy "Public can read active current promotions" on public.promotions for select to anon, authenticated using (is_active = true and (starts_at is null or starts_at <= now()) and (ends_at is null or ends_at >= now()));
drop policy if exists "Admins manage promotions" on public.promotions;
create policy "Admins manage promotions" on public.promotions for all to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid())) with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
drop policy if exists "Public can read social profile links" on public.site_settings;
create policy "Public can read social profile links" on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "Admins manage social profile links" on public.site_settings;
create policy "Admins manage social profile links" on public.site_settings for all to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid())) with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
grant select on public.promotions to anon, authenticated;
grant select, insert, update, delete on public.promotions to authenticated;
grant select on public.site_settings to anon, authenticated;
grant insert, update, delete on public.site_settings to authenticated;
