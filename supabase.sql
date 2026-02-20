-- 1) 创建 notes 表
create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  content text not null,
  image_url text not null,
  created_at timestamptz not null default now()
);

alter table public.notes enable row level security;

-- 2) 访客可读
drop policy if exists "Public can read notes" on public.notes;
create policy "Public can read notes"
on public.notes
for select
to anon, authenticated
using (true);

-- 3) 允许发布（最简方案：匿名也可写）
drop policy if exists "Public can insert notes" on public.notes;
create policy "Public can insert notes"
on public.notes
for insert
to anon, authenticated
with check (true);

-- 4) 创建公开图片桶
insert into storage.buckets (id, name, public)
values ('notes-images', 'notes-images', true)
on conflict (id) do nothing;

-- 5) 访客可读图片
drop policy if exists "Public can read images" on storage.objects;
create policy "Public can read images"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'notes-images');

-- 6) 允许上传图片（最简方案：匿名也可写）
drop policy if exists "Public can upload images" on storage.objects;
create policy "Public can upload images"
on storage.objects
for insert
to anon, authenticated
with check (bucket_id = 'notes-images');
