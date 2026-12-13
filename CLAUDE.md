# CityCare — instructions pour Claude
## Contexte
Projet universitaire L3 (FSO Oujda), équipe de 4 débutants. App Flutter Android de signalement d'incidents urbains.
Le code doit être SIMPLE, lisible, explicable en soutenance. Pas de sur-ingénierie.

## Règles techniques (obligatoires)
- Flutter stable 3.50, Dart 3.14. Android uniquement. Ne jamais modifier les versions AGP/Gradle/Kotlin.
- État : provider + ChangeNotifier. Navigation : Navigator.push simple (pas de go_router).
- Modèles : fromMap/toMap écrits à la main (pas de freezed, pas de build_runner).
- Supabase : supabase_flutter, inserts/updates directs depuis Dart (pas de RPC, pas d'Edge Functions).
- Clés : lib/config.dart (gitignoré). JAMAIS de clé secret/service_role dans le code.
- Règles de statut UNIQUEMENT dans lib/features/incidents/domain/status_rules.dart (+ tests).
- Doublons : Geolocator.distanceBetween, rayon 50 m, même catégorie, ticket ouvert.

## Architecture (notée) — feature-first
lib/
  main.dart, app.dart (thème), config.dart
  core/ (theme.dart, widgets/ partagés, utils/)
  features/<feature>/{data,domain,presentation}/
    data = accès Supabase (repository), domain = modèles + règles pures, presentation = écrans + ChangeNotifier
Features : auth, incidents, admin, agent, map, notifications, dashboard

## UI
- Toute l'interface en FRANÇAIS. Material 3, ColorScheme.fromSeed(0xFF0E7C66), google_fonts Inter.
- Réutiliser core/widgets : StatusChip, IncidentCard, PrimaryButton, EmptyState, LoadingView.
- Toujours gérer : chargement, erreur (SnackBar en français), liste vide.

## Statuts
soumis → valide → assigne → en_cours → resolu → cloture ; rejete (motif obligatoire) depuis soumis/valide.

## Façon de travailler
- Petites étapes. Après chaque modification : flutter analyze puis flutter test.
- Explique brièvement chaque fichier créé (commentaires simples en français).
- Ne pas lancer de refactor global sans demande. Proposer un plan d'abord.
- Message de commit suggéré à la fin de chaque tâche (feat:, fix:, chore:).