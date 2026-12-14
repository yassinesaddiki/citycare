-- Table des notifications (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run » (après policies_admin.sql,
-- qui crée is_admin()). Le script peut être relancé sans erreur.
--
-- Une ligne = une notification pour UN utilisateur. Elle est insérée depuis
-- Dart (admin ou agent) à chaque changement de statut d'un ticket.

create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  incident_id uuid references public.incidents(id) on delete cascade,
  title       text not null,
  body        text not null,
  is_read     boolean not null default false,
  created_at  timestamptz not null default now()
);

alter table public.notifications enable row level security;

-- 1. Lire : chacun lit SES notifications.
drop policy if exists "lit ses notifications" on public.notifications;
create policy "lit ses notifications"
on public.notifications for select
to authenticated
using (user_id = auth.uid());

-- 2. Marquer comme lu : chacun modifie SES notifications.
drop policy if exists "modifie ses notifications" on public.notifications;
create policy "modifie ses notifications"
on public.notifications for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- 3. Créer : seulement pour l'auteur ou l'agent d'un ticket, et seulement
--    par l'admin ou par l'agent de ce ticket (pas de notification « pirate »).
drop policy if exists "cree une notification de ticket" on public.notifications;
create policy "cree une notification de ticket"
on public.notifications for insert
to authenticated
with check (
  exists (
    select 1 from public.incidents i
    where i.id = incident_id
      and (user_id = i.reporter_id or user_id = i.agent_id)
      and (public.is_admin() or i.agent_id = auth.uid())
  )
);

-- 4. Realtime : l'app reçoit en direct les nouvelles notifications
--    (la RLS s'applique : chacun ne reçoit que les siennes).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
