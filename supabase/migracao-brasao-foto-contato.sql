-- Liga Agreste Manager: brasão do time, foto do atleta e
-- contato privado do responsável. Rodar uma vez no SQL Editor.
alter table public.teams add column if not exists crest_url text not null default '';
alter table public.athletes add column if not exists photo_url text not null default '';

create table if not exists public.team_contacts (
  team_id uuid primary key references public.teams (id) on delete cascade,
  manager_name text not null default '',
  manager_phone text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.team_contacts enable row level security;

drop policy if exists "contato time leitura" on public.team_contacts;
create policy "contato time leitura" on public.team_contacts
  for select using (
    public.is_team_manager(team_id)
    or exists (
      select 1 from public.teams t
      where t.id = team_id and public.is_championship_owner(t.championship_id)
    )
  );

drop policy if exists "contato time escrita" on public.team_contacts;
create policy "contato time escrita" on public.team_contacts
  for all using (
    public.is_team_manager(team_id)
    or exists (
      select 1 from public.teams t
      where t.id = team_id and public.is_championship_owner(t.championship_id)
    )
  ) with check (
    public.is_team_manager(team_id)
    or exists (
      select 1 from public.teams t
      where t.id = team_id and public.is_championship_owner(t.championship_id)
    )
  );

alter table public.championships add column if not exists logo_url text not null default '';
