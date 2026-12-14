-- Politiques RLS pour la détection des doublons et « Moi aussi » (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run » (après policies_admin.sql,
-- qui crée is_admin()). Le script peut être relancé sans erreur.

-- 1. Compteur « Moi aussi » : 0 par défaut (nombre de soutiens, sans l'auteur).
alter table public.incidents
  add column if not exists me_too_count integer not null default 0;

-- 2. Lecture : un utilisateur connecté lit les tickets OUVERTS
--    (nécessaire pour chercher les doublons autour de sa position).
--    Les noms restent protégés : ils sont dans profiles, pas dans incidents.
drop policy if exists "connecte lit les tickets ouverts" on public.incidents;
create policy "connecte lit les tickets ouverts"
on public.incidents for select
to authenticated
using (status in ('soumis', 'valide', 'assigne', 'en_cours'));

-- 3. Modification : un utilisateur connecté peut modifier un ticket ouvert...
drop policy if exists "connecte appuie moi aussi" on public.incidents;
create policy "connecte appuie moi aussi"
on public.incidents for update
to authenticated
using (status in ('soumis', 'valide', 'assigne', 'en_cours'))
with check (status in ('soumis', 'valide', 'assigne', 'en_cours'));

-- 4. ... mais ce trigger limite ce droit : si l'utilisateur n'est ni admin,
--    ni l'agent du ticket, ni son auteur, il ne peut QUE faire +1 sur
--    me_too_count. Toute autre colonne modifiée = erreur.
create or replace function public.protect_me_too()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if public.is_admin()
     or old.agent_id = auth.uid()
     or old.reporter_id = auth.uid() then
    return new;
  end if;
  if new.me_too_count <> old.me_too_count + 1
     or (to_jsonb(new) - 'me_too_count' - 'updated_at')
        <> (to_jsonb(old) - 'me_too_count' - 'updated_at') then
    raise exception 'Seul « Moi aussi » (+1) est permis sur ce ticket';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_me_too on public.incidents;
create trigger protect_me_too
before update on public.incidents
for each row execute function public.protect_me_too();
