-- Shirli Karaoke: run this entire script in Supabase > SQL Editor > New query
create table if not exists public.karaoke_songs (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  artist text,
  lyrics jsonb not null default '[]'::jsonb,
  timings jsonb not null default '[]'::jsonb,
  audio_path text,
  updated_at timestamptz not null default now()
);

alter table public.karaoke_songs enable row level security;

drop policy if exists "Users can read own karaoke songs" on public.karaoke_songs;
create policy "Users can read own karaoke songs"
on public.karaoke_songs for select to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert own karaoke songs" on public.karaoke_songs;
create policy "Users can insert own karaoke songs"
on public.karaoke_songs for insert to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update own karaoke songs" on public.karaoke_songs;
create policy "Users can update own karaoke songs"
on public.karaoke_songs for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "Users can delete own karaoke songs" on public.karaoke_songs;
create policy "Users can delete own karaoke songs"
on public.karaoke_songs for delete to authenticated
using (auth.uid() = user_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('karaoke-audio', 'karaoke-audio', false, 104857600, array['audio/mpeg','audio/mp3','audio/wav','audio/x-wav','audio/mp4','audio/aac','audio/ogg','audio/webm','audio/flac'])
on conflict (id) do update set public = false, file_size_limit = 104857600;

drop policy if exists "Users can read own karaoke audio" on storage.objects;
create policy "Users can read own karaoke audio"
on storage.objects for select to authenticated
using (bucket_id = 'karaoke-audio' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Users can upload own karaoke audio" on storage.objects;
create policy "Users can upload own karaoke audio"
on storage.objects for insert to authenticated
with check (bucket_id = 'karaoke-audio' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Users can update own karaoke audio" on storage.objects;
create policy "Users can update own karaoke audio"
on storage.objects for update to authenticated
using (bucket_id = 'karaoke-audio' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'karaoke-audio' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Users can delete own karaoke audio" on storage.objects;
create policy "Users can delete own karaoke audio"
on storage.objects for delete to authenticated
using (bucket_id = 'karaoke-audio' and (storage.foldername(name))[1] = auth.uid()::text);
