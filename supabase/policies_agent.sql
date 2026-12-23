-- Politiques RLS de l'agent municipal (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run ». Le script peut être
-- relancé sans erreur (if not exists / drop ... if exists avant chaque create).

-- 1. Profil : option « Autoriser les agents à m'appeler » (faux par défaut).
alter table public.profiles
  add column if not exists allow_calls boolean not null default false;

-- 2. Tickets : l'agent lit les tickets qui lui sont assignés.
drop policy if exists "agent lit ses tickets" on public.incidents;
create policy "agent lit ses tickets"
on public.incidents for select
to authenticated
using (agent_id = auth.uid());

-- 3. Tickets : l'agent fait avancer SES tickets.
--    using      : ticket à lui, au statut assigne ou en_cours (avant)
--    with check : ticket toujours à lui, au statut en_cours ou resolu (après)
--    → il ne peut ni se désassigner, ni clôturer, ni rejeter.
drop policy if exists "agent modifie ses tickets" on public.incidents;
create policy "agent modifie ses tickets"
on public.incidents for update
to authenticated
using (agent_id = auth.uid() and status in ('assigne', 'en_cours'))
with check (agent_id = auth.uid() and status in ('en_cours', 'resolu'));

-- 4. Profils : l'agent lit le profil de l'auteur d'un de SES tickets,
--    seulement si le ticket n'est pas anonyme (anonymat garanti par le serveur).
drop policy if exists "agent lit l'auteur de ses tickets" on public.profiles;
create policy "agent lit l'auteur de ses tickets"
on public.profiles for select
to authenticated
using (
  exists (
    select 1 from public.incidents i
    where i.reporter_id = profiles.id
      and i.agent_id = auth.uid()
      and not i.is_anonymous
  )
);

-- 5. Photos : un utilisateur connecté peut envoyer une photo dans le bucket
--    (photo « après » de l'agent). Le bucket est public en lecture.
drop policy if exists "agent envoie la photo apres" on storage.objects;
create policy "agent envoie la photo apres"
on storage.objects for insert
to authenticated
with check (bucket_id = 'incident-photos');
