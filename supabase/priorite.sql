-- Priorité et sous-catégorie d'un ticket (CityCare).
-- À coller dans Supabase > SQL Editor puis « Run ». Le script peut être
-- relancé sans erreur (if not exists).
-- Les deux colonnes sont remplies par l'admin à la validation
-- (la politique « admin modifie les tickets » le permet déjà).

alter table public.incidents
  add column if not exists priority text
    check (priority in ('basse', 'moyenne', 'haute', 'critique'));

alter table public.incidents
  add column if not exists subcategory text;
