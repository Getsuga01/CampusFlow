-- ============================================================
-- CampusFlow · esquema Supabase (PostgreSQL — plano gratuito)
-- Espelha o modelo inferido no documento "Engenharia reversa do
-- monday.com": quadros com esquema mutável (colunas, grupos e
-- automações em jsonb) e itens com column_values jsonb.
--
-- Como usar:
--   1. Crie um projeto gratuito em https://supabase.com
--   2. Abra "SQL Editor" → "New query" → cole este arquivo → Run
--   3. No CampusFlow: Configurações → cole a URL do projeto e a
--      chave anônima (anon public) → "Conectar ao Supabase"
-- ============================================================

create extension if not exists pgcrypto;

create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  icon text default '📁',
  kind text default 'student',              -- 'student' | 'institution'
  created_at timestamptz default now()
);

create table if not exists public.members (
  id text primary key,                      -- id do usuário no app
  name text not null,
  email text,
  color text default '#6161ff',
  role text default 'member'                -- 'owner' | 'member' | 'viewer'
);

create table if not exists public.boards (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid references public.workspaces(id) on delete cascade,
  name text not null,
  icon text default '📋',
  description text default '',
  template text,
  columns jsonb default '[]',               -- registro de colunas tipadas do quadro
  groups jsonb default '[]',
  automations jsonb default '[]',           -- regras gatilho → condição → ação
  view jsonb default '{}',                  -- aba ativa, filtros, ordenação, ocultas
  created_at timestamptz default now()
);

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  board_id uuid references public.boards(id) on delete cascade,
  group_id uuid,
  name text not null default 'Novo item',
  position double precision default 0,      -- índice fracionário: reordena sem reescrever tudo
  state text default 'active',              -- 'active' | 'archived' (excluir = arquivar primeiro)
  column_values jsonb default '{}',         -- valores por coluna — esquema flexível
  created_by text,
  updated_at timestamptz default now()
);

create table if not exists public.updates (
  id uuid primary key default gen_random_uuid(),
  board_id uuid references public.boards(id) on delete cascade,
  item_id uuid references public.items(id) on delete cascade,
  author_id text,
  body text not null,
  created_at timestamptz default now()
);

create table if not exists public.activity_log (
  id uuid primary key default gen_random_uuid(),
  board_id uuid references public.boards(id) on delete cascade,
  item_id uuid,
  actor_id text,
  event text not null,
  before jsonb,
  after jsonb,
  col_id text,
  at timestamptz default now()
);

-- Índices: GIN sobre column_values permite filtrar/agregar por
-- qualquer valor de coluna tipada sem esquema fixo (como o mondayDB).
create index if not exists items_board_idx      on public.items (board_id);
create index if not exists items_values_gin     on public.items using gin (column_values);
create index if not exists updates_item_idx     on public.updates (item_id);
create index if not exists activity_board_idx   on public.activity_log (board_id);
create index if not exists boards_ws_idx        on public.boards (workspace_id);

-- ------------------------------------------------------------
-- Tempo real: publica as tabelas para postgres_changes
-- (ignora aviso se a tabela já estiver na publicação)
-- ------------------------------------------------------------
do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.boards;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.updates;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.workspaces;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.members;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.activity_log;
exception when duplicate_object then null; end $$;

-- ------------------------------------------------------------
-- ⚠️ DEMO — acesso aberto para a chave anônima (o app roda sem
-- login). Para produção: ative o Supabase Auth, cadastre os
-- usuários em public.members com id = auth.uid() e troque as
-- políticas abaixo por regras com auth.uid().
-- ------------------------------------------------------------
alter table public.workspaces   enable row level security;
alter table public.members      enable row level security;
alter table public.boards       enable row level security;
alter table public.items        enable row level security;
alter table public.updates      enable row level security;
alter table public.activity_log enable row level security;

drop policy if exists "cf_anon_all_ws"  on public.workspaces;
drop policy if exists "cf_anon_all_me"  on public.members;
drop policy if exists "cf_anon_all_bds" on public.boards;
drop policy if exists "cf_anon_all_it"  on public.items;
drop policy if exists "cf_anon_all_up"  on public.updates;
drop policy if exists "cf_anon_all_ac"  on public.activity_log;

create policy "cf_anon_all_ws"  on public.workspaces   for all to anon, authenticated using (true) with check (true);
create policy "cf_anon_all_me"  on public.members      for all to anon, authenticated using (true) with check (true);
create policy "cf_anon_all_bds" on public.boards       for all to anon, authenticated using (true) with check (true);
create policy "cf_anon_all_it"  on public.items        for all to anon, authenticated using (true) with check (true);
create policy "cf_anon_all_up"  on public.updates      for all to anon, authenticated using (true) with check (true);
create policy "cf_anon_all_ac"  on public.activity_log for all to anon, authenticated using (true) with check (true);
