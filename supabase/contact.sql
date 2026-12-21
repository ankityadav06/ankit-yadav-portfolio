create table public.contact (
  id uuid primary key default gen_random_uuid(),
  full_name text not null check (length(btrim(full_name)) between 1 and 120),
  email text not null check (length(email) <= 254 and email ~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'),
  message text check (message is null or length(message) <= 3000),
  created_at timestamptz not null default now()
);
alter table public.contact enable row level security;
revoke all on public.contact from public, anon, authenticated;
grant insert (full_name, email, message) on public.contact to anon, authenticated;
create policy "Visitors may submit contact enquiries" on public.contact for insert to anon, authenticated with check (true);
