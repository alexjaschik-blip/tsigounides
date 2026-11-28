# Η Αθήνα για Τσιγκούνηδες / Athens for Tsigounides

A shared map of everything free in Athens: fruit trees, drinking water, outdoor gyms, free toilets, book swaps and other free stuff. Anyone with the link can add spots. No login needed.

- `index.html`: the whole app (MapLibre map, Greek and English).
- `data/osm_seed.js`: an OpenStreetMap snapshot from 26/11/2026 with 1,097 fruit trees, 219 water spots, 87 gym stations, 148 toilets and 7 book swaps. Licence: ODbL, credited on the map.
- `config.js`: the Supabase address and key. While these are empty the app runs in demo mode.
- `supabase_setup.sql`: creates the shared `spots` and `reports` tables. Visitors can read and add, but never edit or delete.
- `supabase_photos.sql`: adds photo uploads (one per spot). Until it has run, the live page hides the upload and everything else works as before.

## My location
Asked only after a tap on "My location" or "Use where I am", never on page load. The position stays in the browser's memory and is not saved or sent, except as the coordinates of a spot the visitor saves. Like any map, centring on a place loads that area's tiles from the map tile server. Location needs https (or localhost) and may fail inside Instagram or Facebook.

## Photos
The browser redraws each photo as a new JPEG (longest side up to 1600 px, under 600 KB), which removes EXIF and GPS. It goes into a private bucket and stays hidden until approved. These steps are done by the page; someone calling the API directly can skip them, so look at every photo before approving.

### Switch photos on (Alex, one time)
1. Supabase > SQL Editor > New query. Paste all of `supabase_photos.sql`, click Run.
2. In the result table, there should be only the two `spot photos` rules (plus any you made yourself).
3. Reload the site. "Add" now shows Camera and Gallery.
4. Test once: add a spot with a photo. The popup must say it is waiting for approval.

### Approve a photo
1. Table Editor > `spots`, filter `photo_ok` = false. Rows with a `photo_path` are waiting.
2. Storage > `spot-photos` > `pending`: open the file with that name. Check: no faces, no number plates, a real photo of the spot.
3. Good: set that row's `photo_ok` to true. Only approve after you have seen the file.

### Reject or remove a photo
1. In `spots`, set `photo_ok` to false.
2. Storage > `spot-photos` > `pending`: delete the file (use the dashboard, not SQL).
3. In `spots`, set `photo_path` to NULL (or delete the row if the whole spot is spam).

Keep this order. A link already handed out lasts up to 1 hour (someone calling the API directly can request a longer one), so deleting the file is what really removes it; cached copies may linger for a while. Removal requests arrive in `reports` ("Problem?" button).

Orphans: files with no row in `spots` come from failed saves or abuse. They are never shown and can be deleted.

### Known risk
Anyone can upload without login, and there is no rate limit. A script could fill the storage with hidden files, add spam rows, or send non-photo bytes labelled as JPEG (the type check trusts the label). Nothing is shown without approval. Free plan limits, from memory and **not verified**: about 1 GB file storage (roughly 1,700 photos at 600 KB) and about 5 GB traffic a month. Check Supabase > Usage now and then. To stop uploads at once, delete the policy "spot photos: visitors upload".

## Connect the shared database (Alex, one time, about 5 min, free)
1. Go to supabase.com, sign up, and create a new project (name `tsigounides`, region Frankfurt).
2. Open SQL Editor, then New query. Paste all of `supabase_setup.sql` and click Run.
3. Open Project Settings, then API. Copy the **Project URL** and the **anon public** key into `config.js`.
   The anon key is meant to be public. Never use the `service_role` key.
4. Tell Claude it's done. It checks the setup, then publishes to GitHub Pages (only with your yes).

## Tidy up
In Supabase, the Table Editor shows `spots`, where you can delete spam (delete its photo file too), and `reports`, which holds flags from visitors.

## Domain
`tsigkounides.gr` and `athinagiatsigkounides.gr` looked unregistered on 26/11/2026 (no DNS; .gr has no public whois, so this is [Likely], not certain). To connect one, add a `CNAME` file with the domain and point DNS at GitHub Pages.
