-- Schéma de la base Supabase
--
-- Trois tables :
--   scenario_utilisateur : la part de l'Utilisateur (emails + corrigé) → lecture seule
--   scenario_dsi         : la part de la DSI (référentiel du jour)     → lecture seule
--   resultats_parties    : un résultat par partie jouée                → écriture seule
--
-- Principe de sécurité : la clé utilisée par l'app est publique, 
-- n'importe qui peut l'extraire de l'APK. C'est donc la base qui
-- doit refuser ce qui est interdit.
--
-- "anon" est le rôle Postgres de l'app (visiteur sans compte).
-- "authenticated" (utilisateur connecté) n'est pas utilisé, mais on le traite
-- pareil pour ne laisser aucune porte ouverte.

-- Remise à zéro
--
-- drop table if exists public.resultats_parties;
-- drop table if exists public.scenario_utilisateur;
-- drop table if exists public.scenario_dsi;


-- 1. Scénarios
-- Une table par rôle : chaque téléphone ne télécharge que sa part.
--
-- Un scénario n'est jamais modifié : pour corriger un email, on insère une
-- nouvelle version (tutoriel v1 → tutoriel v2). Ainsi chaque résultat reste
-- lié au contenu exact qui a été joué.

create table public.scenario_utilisateur (
  id         text  not null,                    -- nom du scénario, ex. 'tutoriel'
  version    int   not null check (version > 0), -- 1, 2, 3… à chaque correction
  title      text  not null,                    -- nom affiché, ex. 'Journée 0 — Tutoriel'
  content    jsonb not null,                    -- tout le contenu de l'Utilisateur : emails + corrigé
  created_at timestamptz not null default now(),
  primary key (id, version)                     -- un seul 'tutoriel v1' possible
);

create table public.scenario_dsi (
  id         text  not null,                    -- même id que côté Utilisateur
  version    int   not null check (version > 0), -- même version que côté Utilisateur
  title      text  not null,
  content    jsonb not null,                    -- tout le contenu de la DSI : référentiel du jour
  created_at timestamptz not null default now(),
  primary key (id, version)
);

-- On retire tous les droits par défaut, puis on autorise
-- uniquement la lecture. Impossible d'ajouter, modifier ou supprimer.
revoke all    on public.scenario_utilisateur, public.scenario_dsi from anon, authenticated;
grant  select on public.scenario_utilisateur, public.scenario_dsi to   anon, authenticated;

-- RLS activé = tout est refusé, sauf ce qu'une règle autorise.
alter table public.scenario_utilisateur enable row level security;
alter table public.scenario_dsi         enable row level security;

-- Règle : toutes les lignes sont lisibles (le contenu du jeu n'est pas secret).
create policy "lecture des scénarios" on public.scenario_utilisateur
  for select to anon, authenticated
  using (true);

create policy "lecture des scénarios" on public.scenario_dsi
  for select to anon, authenticated
  using (true);


-- 2. Résultats des parties
-- Une ligne par partie, envoyée par le téléphone de l'Utilisateur en fin de journée.
-- Sert à l'analyse pédagogique.

create table public.resultats_parties (
  -- Généré par le téléphone : si l'envoi échoue et que l'app réessaie,
  -- le même id est refusé en doublon → une partie n'est jamais comptée deux fois.
  id uuid primary key,
  pseudo text check (char_length(pseudo) between 1 and 30),

  -- Quel contenu exact a été joué.
  scenario_id      text not null,
  scenario_version int  not null,

  played_at        timestamptz not null default now(),
  duration_seconds int     not null check (duration_seconds between 0 and 7200), -- 2 h max
  score            int     not null check (score between -1000 and 1000),
  quota_reached    boolean not null, -- quota d'emails atteint ?
  timer_expired    boolean not null, -- journée arrêtée par le temps ?

  -- Détail de chaque décision :
  -- [{ "email_id", "decision_taken", "expected_decision", "decision_time_ms" }, …]
  decisions jsonb not null check (
    jsonb_typeof(decisions) = 'array' and jsonb_array_length(decisions) <= 100
  ),

  -- Le scénario joué doit exister : pas de résultat orphelin ou inventé.
  foreign key (scenario_id, scenario_version)
    references public.scenario_utilisateur (id, version)
);

-- Uniquement l'ajout. Aucune lecture, modification ou suppression
-- possible avec la clé publique : les pseudos et scores restent privés.
revoke all    on public.resultats_parties from anon, authenticated;
grant  insert on public.resultats_parties to   anon, authenticated;

-- RLS activé, avec une seule règle qui autorise l'ajout.
-- Toute insertion qui respecte les contraintes "check" ci-dessus est acceptée.
alter table public.resultats_parties enable row level security;

create policy "ajout des résultats" on public.resultats_parties
  for insert to anon, authenticated
  with check (true);
