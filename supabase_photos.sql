-- Photo uploads for Tsigounides. Run AFTER supabase_setup.sql, once, in
-- Supabase > SQL Editor > New query > Run. Safe to run again.
-- Rule: every uploaded photo stays hidden until Alex sets photo_ok = true.

begin;

-- 1) Two new columns on spots ------------------------------------------------
alter table public.spots add column if not exists photo_path text;
alter table public.spots add column if not exists photo_ok boolean not null default false;

-- A row can only point at one file of this exact shape: pending/<random uuid>.jpg
-- (the folder name stays "pending" after approval; photo_ok is what counts).
alter table public.spots drop constraint if exists spots_photo_path_format;
alter table public.spots add constraint spots_photo_path_format check (
  photo_path is null or
  photo_path ~ '^pending/[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$');
-- One file belongs to at most one spot.
create unique index if not exists spots_photo_path_unique on public.spots (photo_path);

-- 2) Visitors may fill in only these columns (so not photo_ok, id, created_at)
revoke insert, update, delete, truncate on public.spots from anon, authenticated;
grant insert (category, kind, lat, lng, name, note, added_by, photo_path) on public.spots to anon;
grant select on public.spots to anon;

-- Second lock. A restrictive rule applies on top of all others, so it still
-- holds if supabase_setup.sql is ever run again.
drop policy if exists "new spots are unapproved" on public.spots;
create policy "new spots are unapproved" on public.spots
  as restrictive for insert to anon, authenticated
  with check (photo_ok = false);

-- 3) Private bucket: JPEG only, 600 KB at most -------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('spot-photos', 'spot-photos', false, 614400, array['image/jpeg'])
on conflict (id) do update
  set public = false, file_size_limit = 614400, allowed_mime_types = array['image/jpeg'];

-- Visitors may add a new file with a valid name, and only while no spot points
-- at that name. So nobody can put a new file where a listed photo was.
-- (objects.name is spelled out: spots also has a column called name.)
drop policy if exists "spot photos: visitors upload" on storage.objects;
create policy "spot photos: visitors upload" on storage.objects
  for insert to anon
  with check (
    bucket_id = 'spot-photos'
    and objects.name ~ '^pending/[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$'
    and not exists (select 1 from public.spots s where s.photo_path = objects.name)
  );

-- Visitors may read (and make links to) approved photos only.
drop policy if exists "spot photos: read approved" on storage.objects;
create policy "spot photos: read approved" on storage.objects
  for select to anon
  using (
    bucket_id = 'spot-photos'
    and exists (select 1 from public.spots s where s.photo_path = objects.name and s.photo_ok)
  );

-- No update and no delete policy: visitors cannot overwrite or remove files.

commit;

notify pgrst, 'reload schema';

-- 4) Check: this lists every storage rule. For visitors there should be only the
-- two "spot photos" rules above. Any other rule without a bucket limit needs a look.
select policyname, permissive, cmd, roles, qual, with_check
from pg_policies where schemaname = 'storage' and tablename = 'objects';
