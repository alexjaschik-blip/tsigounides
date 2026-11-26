-- Η Αθήνα για Τσιγκούνηδες: run once in Supabase > SQL Editor > New query > Run.

create table if not exists public.spots (
  id          uuid primary key default gen_random_uuid(),
  category    text not null check (category in ('trees','water','gym','toilets','books','free')),
  kind        text check (char_length(kind) <= 30),
  lat         double precision not null check (lat between 34 and 42),
  lng         double precision not null check (lng between 19 and 30),
  name        text check (char_length(name) <= 80),
  note        text check (char_length(note) <= 280),
  added_by    text check (char_length(added_by) <= 40),
  created_at  timestamptz not null default now()
);

alter table public.spots enable row level security;

-- Everyone can see spots.
drop policy if exists "read spots" on public.spots;
create policy "read spots" on public.spots for select using (true);

-- Everyone can add a spot. Nobody can edit or delete through the website;
-- Alex tidies up in the Supabase Table Editor.
drop policy if exists "add spots" on public.spots;
create policy "add spots" on public.spots for insert with check (true);

-- "Gone / wrong place" flags for Alex to review. spot_id may be an OSM id (text).
create table if not exists public.reports (
  id         uuid primary key default gen_random_uuid(),
  spot_id    text not null check (char_length(spot_id) <= 60),
  reason     text check (char_length(reason) <= 200),
  created_at timestamptz not null default now()
);
alter table public.reports enable row level security;
drop policy if exists "add reports" on public.reports;
create policy "add reports" on public.reports for insert with check (true);

-- Expose only what the website needs to the public (anon) API role.
grant usage on schema public to anon;
grant select, insert on public.spots to anon;
grant insert on public.reports to anon;
