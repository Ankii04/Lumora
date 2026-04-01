-- ============================================================
--  LUMORA — Supabase Schema
--  Run this SQL in your Supabase project:
--  Dashboard → SQL Editor → New Query → Paste → Run
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ─── MESSAGES ───────────────────────────────────────────────
create table if not exists public.messages (
  id          uuid default uuid_generate_v4() primary key,
  sender_id   uuid references auth.users(id) on delete cascade not null,
  sender_name text not null,
  content     text not null,
  image_url   text,
  created_at  timestamptz default now() not null
);

-- Enable realtime for messages
alter publication supabase_realtime add table public.messages;

-- RLS
alter table public.messages enable row level security;
create policy "Authenticated users can read messages"
  on public.messages for select using (auth.role() = 'authenticated');
create policy "Users can insert their own messages"
  on public.messages for insert with check (auth.uid() = sender_id);
create policy "Users can delete their own messages"
  on public.messages for delete using (auth.uid() = sender_id);

-- ─── STICKY NOTES ───────────────────────────────────────────
create table if not exists public.sticky_notes (
  id         uuid default uuid_generate_v4() primary key,
  user_id    uuid references auth.users(id) on delete cascade not null,
  content    text not null,
  color      text default '#B16CEA',
  created_at timestamptz default now() not null
);

alter table public.sticky_notes enable row level security;
create policy "Authenticated users can read notes"
  on public.sticky_notes for select using (auth.role() = 'authenticated');
create policy "Users can insert their own notes"
  on public.sticky_notes for insert with check (auth.uid() = user_id);
create policy "Users can delete their own notes"
  on public.sticky_notes for delete using (auth.uid() = user_id);

-- ─── SONGS ──────────────────────────────────────────────────
create table if not exists public.songs (
  id         uuid default uuid_generate_v4() primary key,
  user_id    uuid references auth.users(id) on delete cascade not null,
  title      text not null,
  artist     text not null,
  note       text,
  created_at timestamptz default now() not null
);

alter table public.songs enable row level security;
create policy "Authenticated users can read songs"
  on public.songs for select using (auth.role() = 'authenticated');
create policy "Users can insert their own songs"
  on public.songs for insert with check (auth.uid() = user_id);
create policy "Users can delete their own songs"
  on public.songs for delete using (auth.uid() = user_id);

-- ─── WISHLIST ────────────────────────────────────────────────
create table if not exists public.wishlist (
  id          uuid default uuid_generate_v4() primary key,
  user_id     uuid references auth.users(id) on delete cascade not null,
  title       text not null,
  description text,
  is_done     boolean default false,
  created_at  timestamptz default now() not null
);

alter table public.wishlist enable row level security;
create policy "Authenticated users can read wishlist"
  on public.wishlist for select using (auth.role() = 'authenticated');
create policy "Users can insert their own wishlist items"
  on public.wishlist for insert with check (auth.uid() = user_id);
create policy "Users can update their own wishlist items"
  on public.wishlist for update using (auth.uid() = user_id);
create policy "Users can delete their own wishlist items"
  on public.wishlist for delete using (auth.uid() = user_id);

-- ─── MOODS ──────────────────────────────────────────────────
create table if not exists public.moods (
  id         uuid default uuid_generate_v4() primary key,
  user_id    uuid references auth.users(id) on delete cascade not null,
  user_name  text not null,
  emoji      text not null,
  mood_text  text not null,
  date       date not null default current_date,
  created_at timestamptz default now() not null,
  unique(user_id, date)
);

alter table public.moods enable row level security;
create policy "Authenticated users can read moods"
  on public.moods for select using (auth.role() = 'authenticated');
create policy "Users can upsert their own moods"
  on public.moods for insert with check (auth.uid() = user_id);
create policy "Users can update their own moods"
  on public.moods for update using (auth.uid() = user_id);

-- ─── PHOTOS ─────────────────────────────────────────────────
create table if not exists public.photos (
  id         uuid default uuid_generate_v4() primary key,
  user_id    uuid references auth.users(id) on delete cascade not null,
  url        text not null,
  caption    text,
  created_at timestamptz default now() not null
);

alter table public.photos enable row level security;
create policy "Authenticated users can read photos"
  on public.photos for select using (auth.role() = 'authenticated');
create policy "Users can insert their own photos"
  on public.photos for insert with check (auth.uid() = user_id);
create policy "Users can delete their own photos"
  on public.photos for delete using (auth.uid() = user_id);

-- ─── STORAGE BUCKET ──────────────────────────────────────────
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do nothing;

create policy "Anyone can view photos"
  on storage.objects for select using (bucket_id = 'photos');
create policy "Authenticated users can upload photos"
  on storage.objects for insert with check (
    bucket_id = 'photos' and auth.role() = 'authenticated'
  );
create policy "Users can delete their own photos"
  on storage.objects for delete using (
    bucket_id = 'photos' and auth.uid()::text = (storage.foldername(name))[1]
  );
