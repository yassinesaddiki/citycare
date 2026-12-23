-- Schéma de base de CityCare (nouvelle installation Supabase).
-- À coller dans Supabase > SQL Editor puis « Run », AVANT les autres scripts
-- (ordre complet dans le README). Le script peut être relancé sans erreur :
-- sur une base existante, il ne recrée rien (if not exists).

-- 1. Profils : un par utilisateur (créé par l'app à l'inscription).
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text not null default '',
  phone       text not null default '',
  role        text not null default 'citoyen'
                check (role in ('citoyen', 'agent', 'admin', 'analyste')),
  allow_calls boolean not null default false,
  created_at  timestamptz not null default now()
);

-- 2. Tickets (signalements).
create table if not exists public.incidents (
  id              uuid primary key default gen_random_uuid(),
  code            text not null unique,              -- CC-AAAAMMJJ-XXXX
  category        text not null,
  description     text check (char_length(description) <= 500),
  urgency         text not null default 'normale'
                    check (urgency in ('faible', 'normale', 'haute')),
  status          text not null default 'soumis'
                    check (status in ('soumis', 'valide', 'assigne', 'en_cours',
                                      'resolu', 'cloture', 'rejete')),
  reject_reason   text check (reject_reason in ('doublon', 'hors_competence',
                                                'infos_insuffisantes', 'abusif')),
  latitude        double precision,
  longitude       double precision,
  address         text,
  photo_urls      text[] not null default '{}',
  after_photo_url text,
  is_anonymous    boolean not null default false,
  reporter_id     uuid references public.profiles(id) on delete set null,
  agent_id        uuid references public.profiles(id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.incidents enable row level security;

-- 3. Politiques de base du citoyen.
drop policy if exists "utilisateur cree son profil" on public.profiles;
create policy "utilisateur cree son profil"
on public.profiles for insert
to authenticated
with check (id = auth.uid());

drop policy if exists "utilisateur lit son profil" on public.profiles;
create policy "utilisateur lit son profil"
on public.profiles for select
to authenticated
using (id = auth.uid());

drop policy if exists "citoyen cree ses tickets" on public.incidents;
create policy "citoyen cree ses tickets"
on public.incidents for insert
to authenticated
with check (reporter_id = auth.uid());

drop policy if exists "citoyen lit ses tickets" on public.incidents;
create policy "citoyen lit ses tickets"
on public.incidents for select
to authenticated
using (reporter_id = auth.uid());

-- 4. Photos : bucket public « incident-photos » (lecture publique),
--    envoi réservé aux utilisateurs connectés.
insert into storage.buckets (id, name, public)
values ('incident-photos', 'incident-photos', true)
on conflict (id) do nothing;

drop policy if exists "connecte envoie une photo" on storage.objects;
create policy "connecte envoie une photo"
on storage.objects for insert
to authenticated
with check (bucket_id = 'incident-photos');
