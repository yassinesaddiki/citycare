-- Politiques RLS des actions du citoyen sur SES tickets (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run » (après policies_admin.sql,
-- qui crée is_admin()). Le script peut être relancé sans erreur.

-- 1. Modifier : le citoyen modifie son ticket tant qu'il n'est ni clôturé
--    ni rejeté (description, urgence, anonymat, ou clôture).
drop policy if exists "citoyen modifie ses tickets" on public.incidents;
create policy "citoyen modifie ses tickets"
on public.incidents for update
to authenticated
using (reporter_id = auth.uid() and status not in ('cloture', 'rejete'))
with check (reporter_id = auth.uid());

-- 2. Supprimer : seulement avant l'assignation (soumis ou valide).
drop policy if exists "citoyen supprime ses tickets" on public.incidents;
create policy "citoyen supprime ses tickets"
on public.incidents for delete
to authenticated
using (reporter_id = auth.uid() and status in ('soumis', 'valide'));

-- 3. Garde-fou : la RLS ne sait pas limiter les COLONNES. Ce trigger vérifie
--    que l'auteur ne change que description, urgency, is_anonymous, et que
--    le seul statut qu'il peut donner est « cloture ».
--    (Admin et agent du ticket : non concernés, ils ont leurs politiques.)
create or replace function public.protect_citizen_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if old.reporter_id is distinct from auth.uid()
     or public.is_admin()
     or old.agent_id = auth.uid() then
    return new;
  end if;
  if new.status <> old.status and new.status <> 'cloture' then
    raise exception 'Le citoyen peut seulement clôturer son ticket';
  end if;
  if (to_jsonb(new) - 'description' - 'urgency' - 'is_anonymous'
                    - 'status' - 'updated_at')
     <> (to_jsonb(old) - 'description' - 'urgency' - 'is_anonymous'
                       - 'status' - 'updated_at') then
    raise exception 'Champ non modifiable par le citoyen';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_citizen_update on public.incidents;
create trigger protect_citizen_update
before update on public.incidents
for each row execute function public.protect_citizen_update();
