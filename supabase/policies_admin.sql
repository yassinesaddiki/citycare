-- Politiques RLS de l'administrateur (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run ». Le script peut être
-- relancé sans erreur (drop ... if exists avant chaque create).

-- 1. is_admin() : vrai si l'utilisateur connecté a le rôle admin.
--    "security definer" : la fonction lit profiles sans passer par la RLS,
--    sinon une politique sur profiles qui lit profiles tournerait en boucle.
--    Elle n'est utilisée QUE dans les politiques (pas appelée depuis Dart).
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- 2. Tickets : l'admin lit et modifie tous les tickets.
drop policy if exists "admin lit tous les tickets" on public.incidents;
create policy "admin lit tous les tickets"
on public.incidents for select
to authenticated
using (public.is_admin());

drop policy if exists "admin modifie les tickets" on public.incidents;
create policy "admin modifie les tickets"
on public.incidents for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- 3. Profils : l'admin lit tous les profils (liste des agents, utilisateurs)
--    et change les rôles.
drop policy if exists "admin lit tous les profils" on public.profiles;
create policy "admin lit tous les profils"
on public.profiles for select
to authenticated
using (public.is_admin());

drop policy if exists "admin modifie les profils" on public.profiles;
create policy "admin modifie les profils"
on public.profiles for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- 4. Sécurité des rôles : seul un admin peut donner un rôle.
--    Sans ce garde-fou, un citoyen pourrait s'inscrire avec role = 'admin'
--    ou modifier son propre rôle (si une politique lui permet de modifier
--    son profil).
create or replace function public.protect_role()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if public.is_admin() then
    return new;
  end if;
  if tg_op = 'INSERT' and new.role <> 'citoyen' then
    raise exception 'Seul un administrateur peut attribuer ce rôle';
  end if;
  if tg_op = 'UPDATE' and new.role is distinct from old.role then
    raise exception 'Seul un administrateur peut changer un rôle';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_role on public.profiles;
create trigger protect_role
before insert or update on public.profiles
for each row execute function public.protect_role();

-- 5. Premier admin : le trigger bloque les changements de rôle hors admin,
--    mais le SQL Editor (rôle postgres, sans auth.uid()) n'est pas un admin.
--    Pour nommer le premier admin, désactiver le trigger le temps de l'update :
--
--    alter table public.profiles disable trigger protect_role;
--    update public.profiles set role = 'admin' where id = '<uuid du compte>';
--    alter table public.profiles enable trigger protect_role;
