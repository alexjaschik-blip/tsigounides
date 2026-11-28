# Η Αθήνα για Τσιγκούνηδες / Athens for Tsigounides

A shared map of everything free in Athens: fruit trees, drinking water, outdoor gyms, free toilets, book swaps and other free stuff. Anyone with the link can add spots. No login needed.

- `index.html`: the whole app (MapLibre map, Greek and English).
- `og.jpg`, `apple-touch-icon.png`: sharing preview and home-screen icon.
- `data/osm_seed.js`: an OpenStreetMap snapshot from 26/11/2026 with 1,097 fruit trees, 219 water spots, 87 gym stations, 148 toilets and 7 book swaps. Licence: ODbL, credited on the map.
- `config.js`: the Supabase address and key. While these are empty the app runs in demo mode.
- `supabase_setup.sql`: creates the shared `spots` and `reports` tables. Visitors can read and add, but never edit or delete.
- `supabase_photos.sql`: adds photo uploads (one per spot). Until it has run, the live page hides the upload and everything else works as before.

## Tree filters
Tap "Fruit trees". The default is **All trees**: nothing is hidden. A line under the chips says how many are bitter oranges and that they are not for eating raw, and every tree popup shows its group, how the fruit is used, and a caution about ownership, pollution and spray residue.

| Group | Kinds | In the 26/11/2026 snapshot |
|---|---|---|
| Eat as it is | carob, fig, orange, mandarin, grapefruit, pomegranate, mulberry, loquat | 30 (20 carob, 10 fig) |
| For the kitchen | bitter orange, olive, lemon | 1,067 (817, 212, 38) |
| Check first | almond, other / unknown | 0 (chip hidden until there is one) |

A visitor row with no kind, or a kind the page does not know, counts as "Other / unknown". "In season now" is a separate switch that combines with a group or a kind; it uses the month on the visitor's device. Each chip's number is what you see after tapping it. Of the 1,097 snapshot trees, 940 are in a small area of Piraeus (around 37.93 N, 23.64 E).

## Season months
Approximate, set in `index.html` (`months`). Checked on 28/11/2026; they are not measurements for any one tree. "Opened" = the page text was read; "search" = only a search tool's summary was seen (the page did not open here). Re-check before relying on them.

| Kind | Months | Confidence | Source |
|---|---|---|---|
| Bitter orange | Dec-Mar | Likely | [LiFO, Athens, early March 2018: still time to pick](https://www.lifo.gr/tropos-zois/gefsi/tora-einai-i-epohi-gia-marmelada-nerantzi-apo-tis-nerantzies-tis-athinas) (opened, names no months); [Visit Greece: ripe Dec-Jan](https://www.visitgreece.gr/en/blog/recipes/spoon-sweet-bitter-orange-nerantzi) (search) |
| Olive | Oct-Jan | Likely | [Wikipedia: Mediterranean harvest from October; raw olives need curing](https://en.wikipedia.org/wiki/Olive) (opened); [Discover Greece: late Sep to late Jan](https://www.discovergreece.com/travel-ideas/cover-story/how-experience-olive-harvest-greece) (search) |
| Lemon | Nov-May | Guessing | [FreshPlaza: Greek season winding down in spring](https://www.freshplaza.com/article/9828944/last-call-for-greek-lemons/); [Greekstar: months differ by variety, some in summer](https://www.greekstar.gr/index.php/en/citrus-fruits) (both search) |
| Fig | Aug-Sep | Likely | [Wikipedia: early Aug to early Oct, Northern Hemisphere](https://en.wikipedia.org/wiki/Fig) (opened); some trees are earlier |
| Carob | Aug-Oct | Likely | [All About Carob: about 20 Aug to 20 Oct in Greece](http://allaboutcarob.com/members/); [Cyprus Mail: from 15 Aug in Cyprus](https://cyprus-mail.com/2024/07/25/no-carob-collecting-before-august-15-ministry-warns) (both search) |
| Almond | Aug-Sep | Likely | [GAIApedia: 10-15 Aug to 15-20 Sep in Greece](http://www.gaiapedia.gr/gaiapedia/index.php/%CE%A3%CF%85%CE%B3%CE%BA%CE%BF%CE%BC%CE%B9%CE%B4%CE%AE_%CE%B1%CE%BC%CF%85%CE%B3%CE%B4%CE%AC%CE%BB%CF%89%CE%BD) (search); bitter almond caution: [Wikipedia](https://en.wikipedia.org/wiki/Almond) (opened) |
| Pomegranate | Sep-Nov | Likely | [Argiro: late Sep to late Nov](https://www.argiro.gr/mathe-apo-tin-argiro/rodia/) (search) |
| Loquat | Apr-May | Guessing | [Wikipedia: early spring to early summer, general](https://en.wikipedia.org/wiki/Loquat) (opened) |
| Orange, mandarin, grapefruit | Dec-Apr, Nov-Feb, Dec-Apr | Guessing | [Greekstar citrus](https://www.greekstar.gr/index.php/en/citrus-fruits) and general guides (search); grapefruit mostly non-Greek sources |
| Mulberry | none shown | - | no source found |

The short "how it is used" notes are general kitchen knowledge; only the olive curing, carob (dried pods, mildly sweet), bitter orange (pulp not usually eaten raw) and bitter almond points were looked up (Wikipedia).

## Sharing preview
Static Open Graph and Twitter tags in `index.html`, pointing at `https://tsigkounides.gr/og.jpg` (1200x630). `apple-touch-icon.png` is the home-screen icon. The image is a local render of the site's map style with real snapshot tree positions (thinned) in Piraeus, with the map credits on it. If you change the image, keep the credits; apps cache previews, so an old one may stay for a while.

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
