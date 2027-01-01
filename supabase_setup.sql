-- =====================================================================
-- MUTANTIS — Conta online + Ranking global (Supabase)
-- Rode este arquivo inteiro no SQL Editor do Supabase. É idempotente:
-- pode rodar de novo sem apagar dados.
--
-- Segurança:
--  * RLS ligado em todas as tabelas.
--  * Cada usuário só lê/escreve o PRÓPRIO profile, save e entrada de ranking.
--  * O ranking público é uma VIEW só com campos seguros
--    (temporada, nome, nível, vitórias, pontos, elemento do avatar).
--    E-mail, save e user_id NÃO aparecem na view.
--  * NUNCA use a service_role key no jogo: ela ignora o RLS.
--    No cliente vai só a anon public key.
--  * Limite beta: os pontos são calculados no cliente. Os CHECKs e o
--    teto abaixo barram abuso grosseiro, mas um jogador técnico ainda
--    pode inflar a própria pontuação. Pra ranking "sério", o próximo
--    passo é validar batalhas no servidor (Edge Function) — documentado
--    em CONTA_ONLINE.md.
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------- profiles ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 2 and 24),
  avatar_element text not null default 'raio'
    check (avatar_element in ('raio','fogo','gelo','agua','terra','planta','metal','luz','sombra','mente','vento','cosmico')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- saves (1 por usuário) ----------
create table if not exists public.saves (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null check (octet_length(state::text) <= 2097152),
  score integer not null default 0 check (score between 0 and 1000000),
  level integer not null default 1 check (level between 1 and 999),
  wins integer not null default 0 check (wins between 0 and 1000000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- ranking_entries (1 por usuário por temporada mensal) ----------
create table if not exists public.ranking_entries (
  user_id uuid not null references auth.users(id) on delete cascade,
  season text not null check (season ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'),
  display_name text not null check (char_length(btrim(display_name)) between 2 and 24),
  level integer not null default 1 check (level between 1 and 999),
  wins integer not null default 0 check (wins between 0 and 1000000),
  points integer not null default 0 check (points between 0 and 1000000),
  avatar_element text not null default 'raio'
    check (avatar_element in ('raio','fogo','gelo','agua','terra','planta','metal','luz','sombra','mente','vento','cosmico')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, season)
);

create index if not exists ranking_entries_season_points_idx
  on public.ranking_entries (season, points desc, wins desc, level desc);

-- ---------- updated_at automático ----------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists saves_set_updated_at on public.saves;
create trigger saves_set_updated_at
  before update on public.saves
  for each row execute function public.set_updated_at();

drop trigger if exists ranking_entries_set_updated_at on public.ranking_entries;
create trigger ranking_entries_set_updated_at
  before update on public.ranking_entries
  for each row execute function public.set_updated_at();

-- ---------- RLS ----------
alter table public.profiles enable row level security;
alter table public.saves enable row level security;
alter table public.ranking_entries enable row level security;

-- profiles: só o dono
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
  for select to authenticated using (auth.uid() = id);
drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles
  for insert to authenticated with check (auth.uid() = id);
drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "profiles_delete_own" on public.profiles;
create policy "profiles_delete_own" on public.profiles
  for delete to authenticated using (auth.uid() = id);

-- saves: só o dono (ninguém lê o save de outro jogador)
drop policy if exists "saves_select_own" on public.saves;
create policy "saves_select_own" on public.saves
  for select to authenticated using (auth.uid() = user_id);
drop policy if exists "saves_insert_own" on public.saves;
create policy "saves_insert_own" on public.saves
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "saves_update_own" on public.saves;
create policy "saves_update_own" on public.saves
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "saves_delete_own" on public.saves;
create policy "saves_delete_own" on public.saves
  for delete to authenticated using (auth.uid() = user_id);

-- ranking_entries: dono escreve/lê a própria entrada.
-- A leitura pública acontece SÓ pela view ranking_public abaixo.
drop policy if exists "ranking_select_own" on public.ranking_entries;
create policy "ranking_select_own" on public.ranking_entries
  for select to authenticated using (auth.uid() = user_id);
drop policy if exists "ranking_insert_own" on public.ranking_entries;
create policy "ranking_insert_own" on public.ranking_entries
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "ranking_update_own" on public.ranking_entries;
create policy "ranking_update_own" on public.ranking_entries
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "ranking_delete_own" on public.ranking_entries;
create policy "ranking_delete_own" on public.ranking_entries
  for delete to authenticated using (auth.uid() = user_id);

-- ---------- Ranking público (view só com campos seguros) ----------
-- A view roda com os direitos do dono (postgres) e por isso enxerga
-- todas as linhas, mas expõe apenas temporada/nome/nível/vitórias/
-- pontos/elemento. Sem user_id, sem e-mail, sem save.
create or replace view public.ranking_public as
select
  season,
  display_name,
  level,
  wins,
  points,
  avatar_element
from public.ranking_entries;

revoke all on public.ranking_public from public;
grant select on public.ranking_public to anon, authenticated;

-- ---------- Minha posição (sem expor user_id de ninguém) ----------
create or replace function public.my_rank(p_season text)
returns table (position bigint, points integer, wins integer, level integer)
language sql
stable
security definer
set search_path = public
as $$
  select
    (select count(*) + 1
       from public.ranking_entries r2
      where r2.season = r.season
        and (r2.points > r.points
             or (r2.points = r.points and r2.wins > r.wins)
             or (r2.points = r.points and r2.wins = r.wins and r2.level > r.level))) as position,
    r.points, r.wins, r.level
  from public.ranking_entries r
  where r.user_id = auth.uid()
    and r.season = p_season;
$$;

revoke all on function public.my_rank(text) from public;
grant execute on function public.my_rank(text) to authenticated;

-- ---------- Grants das tabelas (RLS continua valendo por cima) ----------
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.saves to authenticated;
grant select, insert, update, delete on public.ranking_entries to authenticated;
-- anon NÃO recebe grant nas tabelas: só lê a view ranking_public.
