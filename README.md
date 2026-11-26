# Η Αθήνα για Τσιγκούνηδες / Athens for Tsigounides

A shared map of everything free in Athens: fruit trees, drinking water, outdoor gyms, free toilets, book swaps and other free stuff. Anyone with the link can add spots. No login needed.

- `index.html`: the whole app (Leaflet map, Greek and English).
- `data/osm_seed.js`: an OpenStreetMap snapshot from 26/11/2026 with 1,097 fruit trees, 219 water spots, 87 gym stations, 148 toilets and 7 book swaps. Licence: ODbL, credited on the map.
- `config.js`: the Supabase address and key. While these are empty the app runs in demo mode.
- `supabase_setup.sql`: creates the shared `spots` and `reports` tables. Visitors can read and add, but never edit or delete.

## Connect the shared database (Alex, one time, about 5 min, free)
1. Go to supabase.com, sign up, and create a new project (name `tsigounides`, region Frankfurt).
2. Open SQL Editor, then New query. Paste all of `supabase_setup.sql` and click Run.
3. Open Project Settings, then API. Copy the **Project URL** and the **anon public** key into `config.js`.
   The anon key is meant to be public. Never use the `service_role` key.
4. Tell Claude it's done. It checks the setup, then publishes to GitHub Pages (only with your yes).

## Tidy up
In Supabase, the Table Editor shows `spots`, where you can delete spam, and `reports`, which holds flags from visitors.

## Domain
`tsigkounides.gr` and `athinagiatsigkounides.gr` looked unregistered on 26/11/2026 (no DNS; .gr has no public whois, so this is [Likely], not certain). To connect one, add a `CNAME` file with the domain and point DNS at GitHub Pages.
