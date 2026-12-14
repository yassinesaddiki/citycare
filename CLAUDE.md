# CityCare — instructions pour Claude
## Contexte
Projet universitaire L3 (FSO Oujda), équipe de 4 débutants. App Flutter Android de signalement d'incidents urbains (Oujda).
Le code doit être SIMPLE, lisible, explicable en soutenance. Pas de sur-ingénierie.
4 rôles (champ `profiles.role`) : citoyen, agent, admin, analyste. L'écran d'accueil dépend du rôle.
Le cahier des charges (`docs/cahier-des-charges-v1.md`) est la V1 : il sert de référence pour le métier, mais en cas de conflit, c'est CE fichier qui décide.

## Règles techniques (obligatoires)
- Flutter stable 3.50, Dart 3.14. Android uniquement. Ne jamais modifier les versions AGP/Gradle/Kotlin.
- État : provider + ChangeNotifier. Navigation : Navigator.push simple (pas de go_router).
- Modèles : fromMap/toMap écrits à la main (pas de freezed, pas de build_runner).
- Supabase : supabase_flutter, inserts/updates directs depuis Dart (pas de RPC, pas d'Edge Functions). Sécurité côté serveur = politiques RLS.
- Photos : Supabase Storage (bucket public `incident-photos`), choisies via image_picker.
- Clés : lib/config.dart (gitignoré). JAMAIS de clé secret/service_role dans le code.
- Règles de statut UNIQUEMENT dans lib/features/incidents/domain/status_rules.dart (+ tests).
- Autres règles pures (une seule source chacune, toutes testées) : `incidents/domain/` duplicate_rules (doublons),
  priority_rules (priorité suggérée, sous-catégories), deadline_rules (échéance, retard), ticket_code ;
  `agent/domain/contact_rules` (appel, itinéraire) ; `map/domain/map_rules` ; `dashboard/domain/dashboard_stats` ;
  `notifications/domain/notification_rules` (qui prévenir, quel texte).
- Doublons : Geolocator.distanceBetween, rayon 50 m, même catégorie, ticket ouvert.
- Pas de nouveau package sans demande : on s'en tient au pubspec actuel.

## Hors périmètre (ne pas ajouter sans demande, même si le cahier V1 en parle)
Riverpod, go_router, freezed/build_runner, RPC SQL, Edge Functions, PostGIS, pg_cron (clôture auto),
FCM/Firebase (push), Google Sign-In, SQLite/sqflite, ARB/arabe, export CSV, notation 1–5 et réouverture,
commentaires, mode hors ligne.

## Architecture (notée) — feature-first
lib/
  main.dart, app.dart (thème), config.dart
  core/ (theme.dart, widgets/ partagés, utils/)
  features/<feature>/{data,domain,presentation}/
    data = accès Supabase (repository), domain = modèles + règles pures, presentation = écrans + ChangeNotifier
Features : auth, incidents, admin, agent, map, notifications, dashboard

## UI
- Toute l'interface en FRANÇAIS. Material 3, ColorScheme.fromSeed(0xFF0E7C66), google_fonts Inter.
- Réutiliser core/widgets : StatusChip, IncidentCard, PrimaryButton, EmptyState, LoadingView, CategoryIcon, RoleHomeScaffold.
- Toujours gérer : chargement, erreur (SnackBar en français), liste vide.

## Statuts
soumis → valide → assigne → en_cours → resolu → cloture ; rejete (motif obligatoire) depuis soumis/valide.
- assigne → assigne : réassignation par l'admin.
- resolu → cloture : confirmation par le citoyen auteur.
- statut ouvert → cloture : le citoyen clôture un ticket « signalé par erreur ».
- Ticket « ouvert » = soumis, valide, assigne, en_cours. cloture et rejete sont définitifs.

## Règles métier (résumé)
- Ticket : catégorie + position (GPS, ou adresse saisie) + 1 à 3 photos. Facultatifs : description (500 car. max),
  précision du lieu (150 car. max). Urgence ressentie : faible / normale (défaut) / haute (affichée « Urgente »). Option anonyme.
- Code ticket : `CC-AAAAMMJJ-XXXX` (ex. CC-20261213-4821), généré en Dart (domain/ticket_code.dart), colonne `code` UNIQUE en base.
- Catégories (priorité par défaut, délai cible) : Éclairage public (moyenne, 72 h), Eau et assainissement (haute, 24 h),
  Voirie (moyenne, 168 h), Propreté (basse, 48 h), Signalisation (haute, 48 h), Espaces verts (moyenne, 168 h), Autre (basse, 168 h).
- Priorités : basse, moyenne, haute, critique. Priorité suggérée = priorité de la catégorie, +1 si urgente, −1 si faible,
  bornée entre basse et critique. L'admin la confirme ou la change à la validation (avec la sous-catégorie).
  (La règle V1 « +1 si Moi aussi ≥ 5 » n'est PAS appliquée.)
- Échéance = date de création + délai cible. Ticket ouvert après l'échéance = « En retard » (badge rouge).
- Motifs de rejet : doublon, hors_competence, infos_insuffisantes, abusif.
- Anonymat : nom caché pour les autres citoyens, les agents et les analystes ; seul l'admin le voit.
- Appeler le citoyen seulement si : téléphone renseigné + `allow_calls` activé + ticket non anonyme.
- Passer à resolu exige une photo « après » prise par l'agent.
- Citoyen : modifie son ticket tant qu'il n'est ni cloture ni rejete ; supprime seulement à soumis ou valide.
- Permissions : citoyen = crée et voit ses tickets ; agent = voit ses tickets assignés, passe à en_cours puis resolu ;
  admin = valide, rejette, assigne, gère les comptes et les catégories ; analyste = tableau de bord en lecture seule (fl_chart).
- Notifications (basiques) : une ligne dans la table `notifications`, insérée depuis Dart à chaque changement de statut,
  un centre de notifications dans l'app, et flutter_local_notifications quand l'app est ouverte. Pas de push FCM.

## Supabase (dossier supabase/)
- Un script SQL par sujet, relançable sans erreur (if not exists, drop ... if exists). Ordre d'exécution dans le README.
- Toute nouvelle table ou politique va dans un script de ce dossier (jamais seulement dans le dashboard Supabase).
- La RLS ne limite pas les colonnes : les garde-fous de colonnes sont des triggers (protect_role, protect_me_too,
  protect_citizen_update), utilisés seulement par les politiques, jamais appelés depuis Dart.

## Release Android
- `flutter build apk --release` → build/app/outputs/flutter-apk/app-release.apk.
- Signature : android/key.properties + android/app/upload-keystore.jks (gitignorés, repo public : ne JAMAIS les commiter).
  Sans ces fichiers, la release est signée avec la clé debug (build.gradle.kts).
- Version : champ `version` du pubspec (ex. 1.0.0+1 ; +1 à chaque nouvel APK).

## Façon de travailler
- Petites étapes. Après chaque modification : flutter analyze puis flutter test.
- Explique brièvement chaque fichier créé (commentaires simples en français).
- Ne pas lancer de refactor global sans demande. Proposer un plan d'abord.
- Ne pas lancer `dart format` sur tout le projet : seulement sur les fichiers modifiés.
- Git : une branche par fonctionnalité (feat/…, fix/…, chore/…) depuis master, petits commits
  (feat:, fix:, chore:), push, PR vers master, merge commit, puis master local à jour.
