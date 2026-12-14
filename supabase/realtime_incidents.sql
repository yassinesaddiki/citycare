-- Supabase Realtime pour les notifications de statut (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run ». Le script peut être
-- relancé sans erreur.
--
-- Ajoute la table incidents à la publication « supabase_realtime » :
-- l'app reçoit alors en direct les UPDATE des tickets.
-- La RLS reste appliquée : chaque utilisateur ne reçoit que les lignes
-- qu'il a le droit de lire (le citoyen : ses propres tickets).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'incidents'
  ) then
    alter publication supabase_realtime add table public.incidents;
  end if;
end;
$$;
