# Ankit Yadav Portfolio

Responsive static portfolio on GitHub Pages. The homepage introduces Ankit, with individual Education, Skills, Projects, Experience and Contact pages.

To preview locally: `python -m http.server 8000` and open `http://localhost:8000`.

## Database-driven tool keyboard

Run `supabase/tools.sql` in a dedicated Supabase project's SQL Editor. The `tools` table has `tool_name` and `icon_code`; browser access is SELECT-only under RLS. Set the project URL and **publishable** (or legacy anon) key in `tools-config.js`. Do not use secret or service-role keys. The site fetches up to nine rows from the Supabase REST API, ordered by tool name, and maps approved icon codes to local icons. With no connection, the page explicitly shows preview tools.
