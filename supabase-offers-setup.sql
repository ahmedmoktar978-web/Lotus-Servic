-- LOTUS SERVICE: customer offers and image attachments
-- Run this entire script once in Supabase SQL Editor.

create table if not exists public.service_offers (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.service_requests(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text not null,
  price text,
  image_urls text[] not null default '{}',
  created_at timestamptz not null default now()
);

alter table public.service_offers enable row level security;

drop policy if exists "Admins can create service offers" on public.service_offers;
create policy "Admins can create service offers"
on public.service_offers for insert to authenticated
with check (lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com');

drop policy if exists "Customers and admin can view service offers" on public.service_offers;
create policy "Customers and admin can view service offers"
on public.service_offers for select to authenticated
using (
  user_id = auth.uid()
  or lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com'
);

drop policy if exists "Admins can update service offers" on public.service_offers;
create policy "Admins can update service offers"
on public.service_offers for update to authenticated
using (lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com')
with check (lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com');

drop policy if exists "Admins can delete service offers" on public.service_offers;
create policy "Admins can delete service offers"
on public.service_offers for delete to authenticated
using (lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com');

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('service-offer-images', 'service-offer-images', true, 8388608, array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public = true, file_size_limit = 8388608,
  allowed_mime_types = array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "Admins can upload offer images" on storage.objects;
create policy "Admins can upload offer images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'service-offer-images'
  and lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com'
);

drop policy if exists "Admins can update offer images" on storage.objects;
create policy "Admins can update offer images"
on storage.objects for update to authenticated
using (bucket_id = 'service-offer-images' and lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com')
with check (bucket_id = 'service-offer-images' and lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com');

drop policy if exists "Admins can delete offer images" on storage.objects;
create policy "Admins can delete offer images"
on storage.objects for delete to authenticated
using (bucket_id = 'service-offer-images' and lower(coalesce(auth.jwt()->>'email','')) = 'ahmedmoktar978@gmail.com');

-- Images are public so customers can display them; only the admin can upload/change/delete.


-- Allow signed-in users to access the table; RLS policies above limit which rows/actions are allowed.
grant select, insert, update, delete on table public.service_offers to authenticated;
