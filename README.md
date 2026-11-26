# Fishing Trip Packer

Phone packing list for fishing trips: a master gear list, a fresh tick-off list per trip, and notes per trip for next time.

- Live: https://superherrie.github.io/fishing-packer/
- Plain static site (no build): `index.html`, `config.js`, `sw.js` (offline shell), `manifest.json`.
- Data: the shared Supabase project, tables `fish_master` (one row) and `fish_trips`, row-level security limited to `fish_members`.
  Schema in `supabase/001_init.sql`.
- Works offline: changes are kept on the phone and synced when there is signal.
