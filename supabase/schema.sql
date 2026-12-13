-- =============================================================
--  Planning des travaux : base de données Supabase (accès libre)
--  À coller en entier dans Supabase > SQL Editor > New query > Run
--  On peut le relancer sans risque. Seules les tables travaux_ sont concernées.
-- =============================================================

-- 1. Les tâches
create table if not exists public.travaux_taches (
  id          uuid primary key default gen_random_uuid(),
  espace      text not null check (espace in ('Couloir','Cuisine','Sdb','Antichambre','Chambre','Terrasse')),
  titre       text not null check (length(titre) between 1 and 300),
  fait        boolean not null default false,
  cout        numeric(12,2),                  -- en DH, vide = à chiffrer
  estimation  boolean not null default false, -- montant repris d'une estimation
  debut       date,
  fin         date,
  responsable text not null default '' check (length(responsable) <= 100),
  tags        text[] not null default '{}',
  priorite    smallint not null default 4 check (priorite between 1 and 4),
  cree_le     timestamptz not null default now(),
  modifie_le  timestamptz not null default now(),
  check (fin is null or debut is null or (fin >= debut and fin - debut <= 30))
);

-- 2. Les commentaires
create table if not exists public.travaux_commentaires (
  id       uuid primary key default gen_random_uuid(),
  tache_id uuid not null references public.travaux_taches(id) on delete cascade,
  texte    text not null check (length(texte) between 1 and 5000),
  auteur   text not null default '' check (length(auteur) <= 100),
  cree_le  timestamptz not null default now()
);
create index if not exists travaux_commentaires_tache_idx on public.travaux_commentaires(tache_id);

-- Date de modification automatique
create or replace function public.travaux_touche_modifie_le()
returns trigger language plpgsql set search_path = public as $$
begin new.modifie_le = now(); return new; end; $$;
drop trigger if exists travaux_taches_modifie_le on public.travaux_taches;
create trigger travaux_taches_modifie_le before update on public.travaux_taches
  for each row execute function public.travaux_touche_modifie_le();

-- 3. Accès libre, limité à ces deux tables
alter table public.travaux_taches       enable row level security;
alter table public.travaux_commentaires enable row level security;

-- (retire les règles de la version avec connexion, si elle a été installée)
drop policy if exists "membres gèrent les tâches" on public.travaux_taches;
drop policy if exists "membres lisent les commentaires" on public.travaux_commentaires;
drop policy if exists "membres ajoutent des commentaires" on public.travaux_commentaires;
drop policy if exists "auteur supprime son commentaire" on public.travaux_commentaires;

drop policy if exists "tout le monde gère les tâches" on public.travaux_taches;
create policy "tout le monde gère les tâches" on public.travaux_taches
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "tout le monde lit les commentaires" on public.travaux_commentaires;
create policy "tout le monde lit les commentaires" on public.travaux_commentaires
  for select to anon, authenticated using (true);
drop policy if exists "tout le monde ajoute des commentaires" on public.travaux_commentaires;
create policy "tout le monde ajoute des commentaires" on public.travaux_commentaires
  for insert to anon, authenticated with check (true);

grant select, insert, update, delete on public.travaux_taches to anon, authenticated;
grant select, insert on public.travaux_commentaires to anon, authenticated;

-- 4. Mises à jour en direct entre appareils
do $$ begin
  begin alter publication supabase_realtime add table public.travaux_taches; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.travaux_commentaires; exception when duplicate_object then null; end;
end $$;
