-- Liga Agreste Manager — banco de dados (Supabase / PostgreSQL)
--
-- Como usar: no painel do Supabase, abra "SQL Editor", cole este arquivo
-- inteiro e clique em "Run". Pode rodar de novo sem apagar dados.
--
-- Formatos: pontosCorridos (tabela única), grupos (fase de grupos +
-- mata-mata) e mataMata (chaveamento direto). Ida e volta vale para
-- pontos corridos e para a fase de grupos.
-- Papéis: organizador, dirigente, atleta, torcedor.
-- Regras gerais:
--   * Torcedor (sem login) lê campeonato ativo/finalizado, times,
--     atletas e jogos — tabela e resultados públicos.
--   * Organizador cria/edita/apaga só os campeonatos dele (e times,
--     atletas e jogos dentro deles).
--   * Dirigente edita só o próprio time e os atletas dele.
--   * Atleta/torcedor logados só leem.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- perfis
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  role text not null default 'torcedor'
    check (role in ('organizador', 'dirigente', 'atleta', 'torcedor')),
  team_id uuid,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------ campeonatos
create table if not exists public.championships (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  modality text not null default 'fut7'
    check (modality in ('fut7', 'futsal', 'campo')),
  category text not null default 'Adulto',
  city text not null default '',
  format text not null default 'pontosCorridos'
    check (format in ('pontosCorridos', 'mataMata', 'grupos')),
  status text not null default 'planejamento'
    check (status in ('planejamento', 'ativo', 'finalizado')),
  start_date date,
  end_date date,
  -- grupos + mata-mata: número de grupos OU tamanho de cada grupo
  -- (ex.: group_size = 5 com 20 times forma 4 grupos no sorteio)
  group_count int not null default 2 check (group_count between 2 and 16),
  group_size int check (group_size is null or group_size between 3 and 20),
  qualifiers_per_group int not null default 2
    check (qualifiers_per_group between 1 and 8),
  -- ida e volta (pontos corridos e fase de grupos)
  double_round boolean not null default false,
  -- regra de suspensão configurável
  yellows_for_suspension int not null default 3
    check (yellows_for_suspension between 2 and 10),
  red_suspension_matches int not null default 1
    check (red_suspension_matches between 1 and 5),
  created_at timestamptz not null default now()
);

-- Bancos criados com a versão anterior: adiciona as colunas novas.
alter table public.championships
  add column if not exists group_count int not null default 2,
  add column if not exists group_size int,
  add column if not exists qualifiers_per_group int not null default 2,
  add column if not exists double_round boolean not null default false,
  add column if not exists yellows_for_suspension int not null default 3,
  add column if not exists red_suspension_matches int not null default 1;

-- ------------------------------------------------------------------ times
create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  championship_id uuid not null
    references public.championships (id) on delete cascade,
  name text not null,
  city text not null default '',
  manager_id uuid references public.profiles (id) on delete set null,
  -- grupo sorteado ('A', 'B', ...) no formato grupos + mata-mata
  group_name text,
  -- false = inscrição do dirigente aguardando aprovação do organizador
  approved boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.teams
  add column if not exists group_name text,
  add column if not exists approved boolean not null default true;

-- Vínculo do perfil (dirigente/atleta) com o time.
alter table public.profiles
  drop constraint if exists profiles_team_id_fkey;
alter table public.profiles
  add constraint profiles_team_id_fkey
  foreign key (team_id) references public.teams (id) on delete set null;

-- ---------------------------------------------------------------- atletas
create table if not exists public.athletes (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  name text not null,
  position text not null default '',
  number int,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------------ jogos
create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  championship_id uuid not null
    references public.championships (id) on delete cascade,
  -- nulos enquanto o confronto do mata-mata está "a definir"
  -- ou quando o time passou direto (folga/bye)
  home_team_id uuid references public.teams (id) on delete cascade,
  away_team_id uuid references public.teams (id) on delete cascade,
  round int not null default 1,
  match_date timestamptz,
  venue text not null default '',
  home_goals int,
  away_goals int,
  status text not null default 'agendado'
    check (status in ('agendado', 'finalizado')),
  live_url text not null default '',
  -- fase do jogo: liga, grupos, oitavas, quartas, semifinal, final...
  phase text not null default 'liga'
    check (phase in ('liga', 'grupos', 'eliminatoria', 'oitavas',
                     'quartas', 'semifinal', 'finalJogo')),
  group_name text,
  -- posição do confronto dentro da fase do mata-mata (0, 1, 2...)
  bracket_position int,
  home_penalties int,
  away_penalties int,
  is_bye boolean not null default false,
  created_at timestamptz not null default now(),
  check (home_team_id is null or away_team_id is null
         or home_team_id <> away_team_id)
);

-- Bancos criados com a versão anterior.
alter table public.matches
  add column if not exists phase text not null default 'liga',
  add column if not exists group_name text,
  add column if not exists bracket_position int,
  add column if not exists home_penalties int,
  add column if not exists away_penalties int,
  add column if not exists is_bye boolean not null default false;
alter table public.matches alter column home_team_id drop not null;
alter table public.matches alter column away_team_id drop not null;

-- ------------------------------------------------- súmula (gols/cartões)
-- Cada lance guarda atleta, time, jogo e minuto: alimenta placar,
-- artilharia, assistências e cartões hoje, e permite pontuar
-- desempenho no futuro sem mudar o banco.
create table if not exists public.match_events (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches (id) on delete cascade,
  championship_id uuid not null
    references public.championships (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  athlete_id uuid references public.athletes (id) on delete set null,
  athlete_name text not null default '',
  type text not null
    check (type in ('gol', 'assistencia', 'cartaoAmarelo', 'cartaoVermelho')),
  minute int,
  created_at timestamptz not null default now()
);

create index if not exists match_events_match_idx
  on public.match_events (match_id);
create index if not exists match_events_championship_idx
  on public.match_events (championship_id, type);
create index if not exists teams_championship_idx
  on public.teams (championship_id);
create index if not exists athletes_team_idx
  on public.athletes (team_id);
create index if not exists matches_championship_idx
  on public.matches (championship_id, round);

-- ------------------------------------------------- funções de apoio (RLS)
create or replace function public.is_championship_owner(champ_id uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.championships c
    where c.id = champ_id and c.owner_id = auth.uid()
  );
$$;

create or replace function public.is_team_manager(team uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.teams t
    where t.id = team and t.manager_id = auth.uid()
  );
$$;

create or replace function public.championship_is_public(champ_id uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.championships c
    where c.id = champ_id and c.status in ('ativo', 'finalizado')
  );
$$;

-- -------------------------------------------------------------------- RLS
alter table public.profiles enable row level security;
alter table public.championships enable row level security;
alter table public.teams enable row level security;
alter table public.athletes enable row level security;
alter table public.matches enable row level security;
alter table public.match_events enable row level security;

-- Perfis: cada um vê e edita só o próprio.
drop policy if exists "perfil proprio leitura" on public.profiles;
create policy "perfil proprio leitura" on public.profiles
  for select using (id = auth.uid());

drop policy if exists "perfil proprio escrita" on public.profiles;
create policy "perfil proprio escrita" on public.profiles
  for all using (id = auth.uid()) with check (id = auth.uid());

-- Campeonatos: público lê ativo/finalizado; dono lê e gerencia os dele.
drop policy if exists "campeonato publico leitura" on public.championships;
create policy "campeonato publico leitura" on public.championships
  for select using (
    status in ('ativo', 'finalizado')
    or owner_id = auth.uid()
    -- dirigente logado enxerga campeonato em planejamento para inscrever
    or auth.uid() is not null
  );

drop policy if exists "campeonato dono escrita" on public.championships;
create policy "campeonato dono escrita" on public.championships
  for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

-- Times: leitura pública se o campeonato é público (ou do dono/dirigente);
-- escrita do organizador dono; dirigente edita o próprio time.
drop policy if exists "time leitura" on public.teams;
create policy "time leitura" on public.teams
  for select using (
    (approved and public.championship_is_public(championship_id))
    or public.is_championship_owner(championship_id)
    or manager_id = auth.uid()
  );

-- Dirigente cadastra a própria equipe e inscreve: entra pendente.
drop policy if exists "time dirigente inscreve" on public.teams;
create policy "time dirigente inscreve" on public.teams
  for insert with check (manager_id = auth.uid() and approved = false);

drop policy if exists "time organizador escrita" on public.teams;
create policy "time organizador escrita" on public.teams
  for all using (public.is_championship_owner(championship_id))
  with check (public.is_championship_owner(championship_id));

drop policy if exists "time dirigente edita o seu" on public.teams;
create policy "time dirigente edita o seu" on public.teams
  for update using (manager_id = auth.uid())
  with check (manager_id = auth.uid());

-- Atletas: leitura acompanha o time; escrita do organizador ou dirigente.
drop policy if exists "atleta leitura" on public.athletes;
create policy "atleta leitura" on public.athletes
  for select using (
    exists (
      select 1 from public.teams t
      where t.id = team_id
        and (
          (t.approved and public.championship_is_public(t.championship_id))
          or public.is_championship_owner(t.championship_id)
          or t.manager_id = auth.uid()
        )
    )
  );

drop policy if exists "atleta escrita" on public.athletes;
create policy "atleta escrita" on public.athletes
  for all using (
    public.is_team_manager(team_id)
    or exists (
      select 1 from public.teams t
      where t.id = team_id
        and public.is_championship_owner(t.championship_id)
    )
  )
  with check (
    public.is_team_manager(team_id)
    or exists (
      select 1 from public.teams t
      where t.id = team_id
        and public.is_championship_owner(t.championship_id)
    )
  );

-- Jogos: leitura pública se o campeonato é público; escrita só do dono.
drop policy if exists "jogo leitura" on public.matches;
create policy "jogo leitura" on public.matches
  for select using (
    public.championship_is_public(championship_id)
    or public.is_championship_owner(championship_id)
  );

drop policy if exists "jogo dono escrita" on public.matches;
create policy "jogo dono escrita" on public.matches
  for all using (public.is_championship_owner(championship_id))
  with check (public.is_championship_owner(championship_id));


-- Dirigente não aprova a própria inscrição nem troca de campeonato:
-- só o organizador dono muda approved/championship_id/manager_id.
create or replace function public.protect_team_approval()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if not public.is_championship_owner(old.championship_id) then
    if new.approved is distinct from old.approved
       or new.championship_id is distinct from old.championship_id
       or new.manager_id is distinct from old.manager_id then
      raise exception 'Só o organizador aprova a inscrição da equipe.';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists teams_protect_approval on public.teams;
create trigger teams_protect_approval
  before update on public.teams
  for each row execute function public.protect_team_approval();

-- Súmula: leitura pública acompanha o campeonato; escrita só do dono.
drop policy if exists "sumula leitura" on public.match_events;
create policy "sumula leitura" on public.match_events
  for select using (
    public.championship_is_public(championship_id)
    or public.is_championship_owner(championship_id)
  );

drop policy if exists "sumula dono escrita" on public.match_events;
create policy "sumula dono escrita" on public.match_events
  for all using (public.is_championship_owner(championship_id))
  with check (public.is_championship_owner(championship_id));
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
