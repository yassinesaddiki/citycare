-- Politiques RLS de l'analyste (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run ». Le script peut être
-- relancé sans erreur (create or replace / drop ... if exists).

-- 1. is_analyste() : vrai si l'utilisateur connecté a le rôle analyste.
--    "security definer" : lit profiles sans passer par la RLS (même raison
--    que is_admin() dans policies_admin.sql). Utilisée QUE dans les politiques.
create or replace function public.is_analyste()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'analyste'
  );
$$;

-- 2. Tickets : l'analyste LIT tous les tickets (tableau de bord).
--    Aucune politique update/insert/delete : lecture seule.
--    Aucune politique sur profiles : il ne voit jamais le nom des citoyens.
drop policy if exists "analyste lit tous les tickets" on public.incidents;
create policy "analyste lit tous les tickets"
on public.incidents for select
to authenticated
using (public.is_analyste());
