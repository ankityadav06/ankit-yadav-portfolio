-- Run in a new Supabase portfolio project. Public tools catalog; no browser writes.
create table if not exists public.tools (
  tool_name text primary key check (length(trim(tool_name)) between 1 and 80),
  icon_code text not null check (icon_code ~ '^[a-z0-9_-]{1,40}$')
);
alter table public.tools enable row level security;
revoke all on table public.tools from anon, authenticated;
grant select on table public.tools to anon, authenticated;
drop policy if exists "Public read tools" on public.tools;
create policy "Public read tools" on public.tools for select to anon, authenticated using (true);
insert into public.tools (tool_name, icon_code) values
  ('Python', 'python'),
  ('PostgreSQL', 'postgresql'),
  ('Power BI', 'powerbi'),
  ('Apache Airflow', 'apacheairflow'),
  ('Docker', 'docker'),
  ('GitHub', 'github'),
  ('Microsoft Excel', 'excel'),
  ('SQL', 'sql'),
  ('Streamlit', 'streamlit')
on conflict (tool_name) do nothing;
