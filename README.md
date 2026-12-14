# CityCare

> **Signalez les problèmes urbains de votre ville.**

CityCare est une application Android (Flutter + Supabase) qui permet aux habitants d'**Oujda** de signaler un problème urbain (lampadaire en panne, fuite d'eau, nid-de-poule, dépôt sauvage…) avec photos et position GPS, puis de suivre son traitement jusqu'à la résolution.

Projet universitaire de L3, module Développement Mobile (Dart / Flutter), Faculté des Sciences d'Oujda, Université Mohammed Premier, 2026–2027.

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)
![Android](https://img.shields.io/badge/Plateforme-Android-3DDC84?logo=android)
![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase)

---

## Télécharger l'APK

La dernière version se trouve dans les [**Releases**](https://github.com/yassinesaddiki/citycare/releases) du dépôt : télécharger `citycare-vX.Y.Z.apk`, l'ouvrir sur le téléphone et autoriser l'installation depuis cette source.

---

## Fonctionnalités

L'écran d'accueil dépend du rôle de l'utilisateur (`profiles.role`).

### Citoyen
- **Signaler** un incident : catégorie, 1 à 3 photos (caméra ou galerie), position GPS ou adresse saisie, description, urgence ressentie, option anonyme.
- **Détection des doublons** : s'il existe déjà un ticket ouvert de la même catégorie à moins de 50 m, l'app propose **« Moi aussi »**, ce qui ajoute un soutien au ticket au lieu d'en créer un nouveau.
- **Mes signalements** : liste et détail avec la frise des statuts.
- **Actions sur son ticket** : confirmer la résolution, clôturer un ticket signalé par erreur, modifier (description, urgence, anonymat), supprimer (avant l'assignation).
- **Carte publique** des tickets ouverts (OpenStreetMap), un marqueur par ticket, coloré selon la catégorie.

### Administrateur
- **Boîte de réception** par statut (à valider, validés, assignés).
- **Valider** avec la sous-catégorie et la priorité (une **priorité suggérée** est pré-remplie), **rejeter** avec un motif obligatoire, **assigner / réassigner** à un agent.
- **Gestion des rôles** des utilisateurs.
- **Carte** des tickets ouverts.

### Agent municipal
- **Mes tâches** : à faire, en cours.
- **Démarrer** l'intervention, puis **résoudre** avec une photo « après » obligatoire.
- **Appeler** le citoyen (seulement si le ticket n'est pas anonyme et que le citoyen l'autorise) et ouvrir l'**itinéraire**.
- **Carte** des tickets ouverts.

### Analyste
- **Tableau de bord** en lecture seule : compteurs (total, ouverts, en retard, résolus), camembert par catégorie, barres par statut (fl_chart).
- **Carte** des tickets ouverts.

### Pour tous
- **Centre de notifications** avec une cloche (pastille des non lues). Une notification est créée à chaque changement de statut et affichée sur le téléphone quand l'app est ouverte.
- Badge rouge **« En retard »** quand un ticket ouvert dépasse son délai cible.

---

## Cycle de vie d'un ticket

```mermaid
stateDiagram-v2
    [*] --> soumis
    soumis --> valide : admin valide
    soumis --> rejete : admin rejette (motif)
    valide --> assigne : admin assigne
    valide --> rejete : admin rejette (motif)
    assigne --> assigne : admin réassigne
    assigne --> en_cours : agent démarre
    en_cours --> resolu : agent résout (photo après)
    resolu --> cloture : citoyen confirme
    soumis --> cloture : citoyen (signalé par erreur)
    valide --> cloture : citoyen (signalé par erreur)
    assigne --> cloture : citoyen (signalé par erreur)
    en_cours --> cloture : citoyen (signalé par erreur)
    cloture --> [*]
    rejete --> [*]
```

Un ticket est **ouvert** quand il est soumis, validé, assigné ou en cours. Clôturé et rejeté sont définitifs.

| Catégorie | Priorité par défaut | Délai cible |
| --- | --- | --- |
| Éclairage public | Moyenne | 72 h |
| Eau et assainissement | Haute | 24 h |
| Voirie | Moyenne | 168 h |
| Propreté | Basse | 48 h |
| Signalisation | Haute | 48 h |
| Espaces verts | Moyenne | 168 h |
| Autre | Basse | 168 h |

Priorité suggérée = priorité de la catégorie, +1 niveau si « Urgente », −1 niveau si « Faible » (entre Basse et Critique).

---

## Stack technique

| Besoin | Choix |
| --- | --- |
| Application | Flutter 3.50 / Dart 3.14, Android uniquement, Material 3, police Inter |
| État | `provider` + `ChangeNotifier` |
| Navigation | `Navigator.push` |
| Backend | Supabase : Auth, PostgreSQL, Storage (photos), Realtime (notifications) |
| Sécurité | Politiques RLS côté serveur (aucune clé secrète dans l'app) |
| Carte | `flutter_map` + tuiles OpenStreetMap |
| Position | `geolocator` (GPS, calcul de distance pour les doublons) |
| Graphiques | `fl_chart` |
| Notifications | table `notifications` + Realtime + `flutter_local_notifications` (pas de push FCM) |

---

## Architecture

Organisation **feature-first** : chaque fonctionnalité a ses couches `data` (accès Supabase), `domain` (modèles et règles pures, testées) et `presentation` (écrans et `ChangeNotifier`).

```
lib/
├── main.dart, app.dart        # démarrage, thème
├── config.dart                # clés Supabase (gitignoré)
├── core/                      # thème, widgets partagés (IncidentCard, StatusChip…)
└── features/
    ├── auth/                  # connexion, inscription, profil, rôles
    ├── incidents/             # signalement, doublons, mes signalements, règles métier
    ├── admin/                 # boîte de réception, validation, rôles
    ├── agent/                 # tâches, résolution, appel, itinéraire
    ├── map/                   # carte publique
    ├── notifications/         # table, centre, notifications locales
    └── dashboard/             # tableau de bord analyste
supabase/                      # scripts SQL (tables, politiques RLS)
test/                          # tests unitaires et widgets
docs/                          # cahier des charges V1
```

Les règles métier sont du **Dart pur**, chacune dans un seul fichier, et toutes sont testées : `status_rules`, `duplicate_rules`, `priority_rules`, `deadline_rules`, `contact_rules`, `notification_rules`…

---

## Installation (développeurs)

### 1. Prérequis
- Flutter **3.50** (stable) et Android Studio (SDK Android)
- Un projet [Supabase](https://supabase.com) (offre gratuite)

### 2. Cloner et installer
```bash
git clone https://github.com/yassinesaddiki/citycare.git
cd citycare
flutter pub get
```

### 3. Clés Supabase
Créer `lib/config.dart` (fichier gitignoré) avec l'URL et la clé **publishable** du projet (Supabase → Project Settings → API Keys) :

```dart
const String supabaseUrl = 'https://<votre-projet>.supabase.co';
const String supabasePublishableKey = 'sb_publishable_...';
```

> Ne jamais mettre la clé `secret` / `service_role` dans l'application.

### 4. Base de données
Dans Supabase → SQL Editor, exécuter les scripts du dossier `supabase/` **dans cet ordre**. Chaque script peut être relancé sans erreur.

| # | Script | Contenu |
| --- | --- | --- |
| 1 | `schema.sql` | Tables `profiles` et `incidents`, politiques de base, bucket photos |
| 2 | `policies_admin.sql` | `is_admin()`, droits admin, protection des rôles |
| 3 | `policies_agent.sql` | Droits agent, option `allow_calls` |
| 4 | `policies_doublons.sql` | Lecture des tickets ouverts, compteur « Moi aussi » |
| 5 | `policies_citoyen.sql` | Modifier, clôturer, supprimer ses tickets |
| 6 | `policies_analyste.sql` | Lecture seule pour l'analyste |
| 7 | `priorite.sql` | Colonnes priorité et sous-catégorie |
| 8 | `notifications.sql` | Table `notifications`, RLS, Realtime |

**Premier administrateur** : créer un compte depuis l'app, puis dans le SQL Editor :
```sql
alter table public.profiles disable trigger protect_role;
update public.profiles set role = 'admin' where id = '<uuid du compte>';
alter table public.profiles enable trigger protect_role;
```

### 5. Lancer
```bash
flutter run
```

---

## Tests

```bash
flutter analyze
flutter test
```

Plus de 140 tests : règles métier, modèles, providers (avec de faux repositories, sans Supabase) et widgets.

---

## Générer l'APK

```bash
flutter build apk --release
```

L'APK est créé dans `build/app/outputs/flutter-apk/app-release.apk`.

**Signature** : la release est signée avec `android/key.properties` + `android/app/upload-keystore.jks`. Ces deux fichiers sont **gitignorés** et ne doivent jamais être commités. S'ils sont absents, l'APK est signé avec la clé debug (suffisant pour tester). Il faut garder le keystore et son mot de passe en lieu sûr : sans eux, impossible de publier une mise à jour qui s'installe par-dessus l'ancienne version.

---

## Équipe

| Membre | Rôle |
| --- | --- |
| Yassine | Chef de projet |
| Riham | Développement |
| Hajar | Développement |
| Moussaoui | Développement |

Encadrant : Pr. Aissa Kerkour El Miad.

Le détail du métier (règles, écrans, diagrammes UML) se trouve dans le [cahier des charges V1](docs/cahier-des-charges-v1.md).

---

Fond de carte © [contributeurs OpenStreetMap](https://www.openstreetmap.org/copyright).
