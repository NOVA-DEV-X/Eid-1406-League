-- Shared online chat for the Eid 1406 league.
create table public.league_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  display_name text not null check (display_name in ('طاها', 'محسن', 'محمدرضا')),
  message text not null check (char_length(btrim(message)) between 1 and 500),
  created_at timestamptz not null default now()
);
create index league_messages_created_at_idx on public.league_messages (created_at desc);
alter table public.league_messages enable row level security;
revoke all on table public.league_messages from anon;
create policy "league messages: authenticated users can read"
  on public.league_messages for select to authenticated
  using ((select auth.uid()) is not null);
create policy "league messages: authenticated users can send as themselves"
  on public.league_messages for insert to authenticated
  with check ((select auth.uid()) = user_id
    and display_name in ('طاها', 'محسن', 'محمدرضا')
    and char_length(btrim(message)) between 1 and 500);
create policy "league messages: users can delete their own"
  on public.league_messages for delete to authenticated
  using ((select auth.uid()) = user_id);
do $$
begin
  if not exists (select 1 from pg_catalog.pg_publication where pubname = 'baas_realtime') then
    create publication baas_realtime;
  end if;
end
$$;
alter publication baas_realtime add table public.league_messages;
