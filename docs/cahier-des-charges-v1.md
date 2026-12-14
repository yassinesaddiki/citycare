# Cahier des charges — CityCare

Dec 10, 2026 · @Yassine S

CityCare est une application mobile Flutter qui permet aux habitants d'Oujda de signaler un problème urbain (éclairage, fuite d'eau, voirie, propreté…) avec photo et position GPS, puis de suivre son traitement jusqu'à la résolution. Ce document décrit tout ce qui sera développé : fonctions, règles, écrans, architecture, base de données Supabase, diagrammes UML, répartition des tâches et planning jusqu'au dépôt final du 01/01/2027.

## Fiche d'identification du projet

| Élément | Valeur |
| --- | --- |
| Nom de l'application | **CityCare** |
| Slogan | « Signalez les problèmes urbains de votre ville » |
| Sujet | Services citoyens — Signalement d'incidents urbains (éclairage, fuites d'eau…) : catégories et suivi du ticket |
| Établissement | Université Mohammed Premier — Faculté des Sciences d'Oujda, Département Informatique |
| Module | Développement Mobile (Dart / Flutter) — Filière IA/DI, Semestre 5 |
| Encadrant | Pr. Aissa Kerkour El Miad |
| Année universitaire | 2026–2027 |
| Équipe | Yassine (chef de projet), Riham, Hajar, Moussaoui |
| Ville pilote | Oujda |
| Plateforme cible | Android (fichier APK) |
| Technologies | Flutter / Dart, Riverpod, Supabase (PostgreSQL, Auth, Storage, Realtime, Edge Functions), Firebase Cloud Messaging |
| Dépôt final | Vendredi 01/01/2027 à 00h00 (aucun dépôt accepté après) |
| Soutenance | Janvier 2027, sous forme d'appel vidéo enregistré |

### Historique des versions

| Version | Date | Auteur | Modifications |
| --- | --- | --- | --- |
| 1.0 | 10/12/2026 | Yassine | Version initiale, intègre les décisions de la réunion d'équipe |

## 1. Contexte et problématique

À Oujda comme dans la plupart des villes marocaines, un citoyen qui remarque un lampadaire éteint, une fuite d'eau ou un nid-de-poule n'a pas de canal simple pour le signaler, ni de moyen de savoir si quelqu'un s'en occupe.

### Situation actuelle

- Le signalement passe par un appel téléphonique, un déplacement à la commune ou les réseaux sociaux.
- Le signalement arrive sans photo, sans position exacte et sans catégorie : le service doit souvent se déplacer pour comprendre le problème.
- Le même problème est signalé plusieurs fois par des personnes différentes, sans lien entre ces signalements.
- Le citoyen ne reçoit aucun retour : il ne sait pas si son signalement a été reçu, traité ou rejeté.
- La commune n'a pas de vue d'ensemble : combien d'incidents, dans quels quartiers, en combien de temps ils sont résolus.

### Solution proposée

CityCare remplace ces canaux par une application mobile unique, utilisée par quatre profils.

| Profil | Ce que CityCare lui apporte |
| --- | --- |
| Citoyen | Signale un problème en moins d'une minute (catégorie, photos, position GPS), reçoit un code de ticket et suit chaque étape par notification |
| Agent de terrain | Reçoit les tickets qui lui sont assignés, avec photos, position et itinéraire ; prouve la résolution par une photo « après » |
| Administrateur | Centralise tous les signalements, valide ou rejette, fixe la priorité, assigne un agent, gère les catégories et les comptes du personnel |
| Analyste | Consulte les statistiques et les rapports (volumes, délais, zones, catégories) pour aider la commune à décider |

### Exemple de parcours

Fatima remarque à 21h30 qu'un lampadaire est éteint sur le boulevard Mohammed V. Elle ouvre CityCare, choisit la catégorie **Éclairage public**, prend une photo ; la position GPS est remplie automatiquement. Elle envoie et reçoit le ticket **CC-2026-000184**. Le lendemain matin, l'administrateur valide le ticket et l'assigne à l'agent Karim. Fatima reçoit une notification à chaque étape. Karim remplace la lampe, ajoute une photo du résultat et passe le ticket à **Résolu**. Fatima confirme : le ticket est **Clôturé**.

Une heure après Fatima, Salma veut signaler le même lampadaire. CityCare détecte un ticket ouvert de la même catégorie à moins de 50 m et lui propose d'appuyer sur **« Moi aussi »** au lieu de créer un doublon. Le compteur du ticket passe à 2, ce qui aide l'administrateur à prioriser et alimente les statistiques.

## 2. Objectifs

Le projet poursuit deux séries d'objectifs : des objectifs produit (ce que l'application doit permettre) et les sept objectifs pédagogiques du module, sur lesquels l'évaluation porte.

### Objectifs produit

| Code | Objectif | Indicateur de réussite (démonstration) |
| --- | --- | --- |
| OP1 | Signaler un incident rapidement | Un signalement complet (catégorie, photo, position) est envoyé en moins de 60 secondes |
| OP2 | Suivre un ticket de bout en bout | Chaque changement de statut apparaît dans l'historique et déclenche une notification |
| OP3 | Éviter les doublons | Un second signalement de même catégorie à moins de 50 m propose « Moi aussi » et incrémente le compteur |
| OP4 | Organiser le traitement | L'administrateur valide, priorise et assigne un ticket à un agent depuis l'application |
| OP5 | Prouver la résolution | Un ticket ne passe à « Résolu » qu'avec une photo « après » prise par l'agent |
| OP6 | Mesurer l'activité | L'analyste consulte les volumes par statut, catégorie, quartier et le délai moyen de résolution |

### Objectifs pédagogiques et leur couverture

| Code | Objectif du module | Comment CityCare le couvre | Section |
| --- | --- | --- | --- |
| O1 | Concevoir à partir d'un besoin réel (cahier des charges, user stories, maquettes) | Ce document, 4 acteurs, user stories avec critères d'acceptation, prototype Figma de tous les écrans | 1 à 12 |
| O2 | Interface ergonomique, responsive et multi-écrans en Dart/Flutter | 27 écrans, 4 parcours selon le rôle, design system commun, adaptation petits et grands écrans | 11, 12 |
| O3 | Architecture en couches data / domain / presentation | Organisation par fonctionnalité, chaque fonctionnalité découpée en 3 couches ; interfaces de dépôts dans domain | 13, 14 |
| O4 | Gestion d'état | Riverpod, utilisé de façon uniforme dans toute l'application | 13 |
| O5 | Persistance locale et/ou cloud | Cloud : Supabase (PostgreSQL + Storage). Local : cache SQLite des données consultées (recommandé, voir 17.7) | 17 |
| O6 | Capacités du smartphone | Caméra, GPS + carte, notifications push, appel téléphonique, ouverture de l'itinéraire | 6, 18 |
| O7 | Tests, Git/GitHub, APK, présentation | Tests unitaires et de widgets, flux Git avec pull requests, APK release signé, vidéo de démonstration | 20 à 23 |

## 3. Périmètre

La version 1.0 livrée le 01/01/2027 contient 30 fonctionnalités, classées selon la méthode MoSCoW : **Must** = indispensable pour la démonstration, **Should** = attendu pour une bonne note, **Could** = bonus si le temps le permet. Chaque fonctionnalité porte un code (F01…F30) réutilisé dans les user stories et le backlog.

### 3.1 Fonctionnalités incluses

| Code | Fonctionnalité | Module | Priorité |
| --- | --- | --- | --- |
| F01 | Inscription et connexion par email + mot de passe | Authentification | Must |
| F02 | Connexion avec un compte Google (Gmail) | Authentification | Must |
| F03 | Profil : nom, email, téléphone, quartier, avatar (les 3 derniers optionnels) + option « Autoriser les agents à m'appeler » | Authentification | Must |
| F04 | Suppression du compte, les signalements restent visibles en anonyme | Authentification | Should |
| F05 | Navigation et écran d'accueil selon le rôle (citoyen, agent, administrateur, analyste) | Socle | Must |
| F06 | Formulaire de signalement sur un seul écran : catégorie, 1 à 3 photos, position GPS automatique ou adresse manuelle, précision du lieu, description, urgence ressentie, option anonyme | Signalement | Must |
| F07 | Détection de doublons (même catégorie, moins de 50 m, ticket ouvert) avec bouton « Moi aussi » et compteur | Signalement | Must |
| F08 | Écran de confirmation : code du ticket, statut, délai cible, bouton « Suivre mon signalement » | Signalement | Must |
| F09 | Liste « Mes signalements » avec filtres par statut | Suivi | Must |
| F10 | Détail du ticket : photos avant/après, carte, historique des statuts | Suivi | Must |
| F11 | Modifier un signalement (jusqu'à la clôture), le supprimer (avant assignation), le clôturer s'il a été créé par erreur | Suivi | Must |
| F12 | Confirmer la résolution ou rouvrir le ticket (sous 7 jours) et noter l'intervention de 1 à 5 | Suivi | Should |
| F13 | Clôture automatique 7 jours après la résolution | Suivi | Should |
| F14 | Carte publique des incidents en cours, sans l'identité des auteurs | Carte | Should |
| F15 | Boîte de réception de l'administrateur avec filtres (statut, catégorie, priorité, quartier) | Administration | Must |
| F16 | Validation (sous-catégorie, priorité finale) ou rejet avec motif | Administration | Must |
| F17 | Assignation d'un ticket à un agent | Administration | Must |
| F18 | Gestion des catégories et sous-catégories | Administration | Should |
| F19 | Création et désactivation des comptes agents et analystes | Administration | Must |
| F20 | Liste « Mes tâches » de l'agent, triée par priorité et retard, avec carte | Agent | Must |
| F21 | Passage à « En cours » puis « Résolu » avec photo « après » obligatoire | Agent | Must |
| F22 | Appeler le citoyen (s'il l'a autorisé) et ouvrir l'itinéraire dans Google Maps | Agent | Should |
| F23 | Tableau de bord : tickets par statut, catégorie, quartier, délai moyen, tickets en retard, évolution sur 30 jours | Analyste | Must |
| F24 | Carte des incidents filtrable par période et catégorie | Analyste | Could |
| F25 | Export CSV des tickets | Analyste | Should |
| F26 | Notifications push à chaque changement de statut et centre de notifications | Notifications | Must |
| F27 | Commentaires sur un ticket (citoyen, agent, administrateur) | Suivi | Could |
| F28 | Cache local SQLite des catégories et des tickets consultés | Socle | Should |
| F29 | Interface en arabe (RTL) | Socle | Could |
| F30 | Mode sombre | Socle | Could |

### 3.2 Hors périmètre de la version 1.0

| Élément exclu | Raison |
| --- | --- |
| Mode hors ligne (brouillons envoyés plus tard) | Décision d'équipe : une connexion est nécessaire pour signaler |
| Vidéo et note vocale dans un signalement | Décision d'équipe : photos uniquement (3 maximum) |
| Vérification de l'email et réinitialisation du mot de passe | Décision d'équipe ; la connexion Google couvre l'oubli de mot de passe |
| Plusieurs services (éclairage, eau…) avec leurs propres administrateurs | Décision d'équipe : un seul rôle administrateur pour toutes les catégories |
| Version iOS, site web d'administration | L'évaluation porte sur une application mobile Android (APK) |
| Chat en temps réel, paiement, connexion par SMS | Hors sujet ou coûteux |
| Classification automatique par intelligence artificielle | Évolution possible, citée dans les perspectives du rapport |

## 4. Acteurs et rôles

CityCare est une seule application : l'utilisateur se connecte et l'écran d'accueil dépend de son rôle, stocké dans son profil. Un compte créé depuis l'application est toujours un compte citoyen ; les autres rôles sont attribués par création de compte.

### 4.1 Acteurs

| Acteur | Type | Description | Comment le compte est créé |
| --- | --- | --- | --- |
| Citoyen | Humain, principal | Habitant d'Oujda qui signale et suit des incidents | Inscription libre (email + mot de passe ou Google) |
| Agent | Humain | Technicien de terrain (électricien, plombier, voirie…) qui traite les tickets assignés | Créé par l'administrateur (email + mot de passe) |
| Administrateur | Humain | Superviseur de la commune : valide, priorise, assigne, gère catégories et comptes | Créé par l'équipe de développement (script de données initiales) |
| Analyste | Humain | Consulte les statistiques et exporte les rapports, sans modifier les tickets | Créé par l'administrateur |
| Supabase | Système externe | Authentification, base de données, stockage des photos, temps réel, fonctions serveur | — |
| Firebase Cloud Messaging | Système externe | Livraison des notifications push sur Android | — |
| Planificateur (pg\_cron) | Système | Clôture automatique des tickets résolus depuis 7 jours | — |

### 4.2 Matrice des permissions

Oui = autorisé ; « Siens » = uniquement sur ses propres tickets ; « Assignés » = uniquement sur les tickets qui lui sont assignés. Ces règles sont appliquées côté serveur par les politiques RLS de Supabase (section 17), pas seulement masquées dans l'interface.

| Action | Citoyen | Agent | Administrateur | Analyste |
| --- | --- | --- | --- | --- |
| Créer un signalement | Oui | Non | Non | Non |
| Appuyer « Moi aussi » | Oui | Non | Non | Non |
| Voir le détail d'un ticket | Siens | Assignés | Tous | Tous (sans identité) |
| Voir les incidents sur la carte publique | Oui | Oui | Oui | Oui |
| Modifier un signalement | Siens, avant clôture | Non | Oui | Non |
| Supprimer un signalement | Siens, avant assignation | Non | Non | Non |
| Valider / rejeter | Non | Non | Oui | Non |
| Fixer la sous-catégorie et la priorité finale | Non | Non | Oui | Non |
| Assigner un agent | Non | Non | Oui | Non |
| Passer à En cours / Résolu | Non | Assignés | Oui | Non |
| Confirmer, rouvrir, noter | Siens | Non | Non | Non |
| Appeler l'auteur | Non | Assignés, si autorisé | Oui, si autorisé | Non |
| Voir l'identité d'un auteur anonyme | Non | Non | Oui (modération) | Non |
| Gérer les catégories | Non | Non | Oui | Non |
| Créer / désactiver agents et analystes | Non | Non | Oui | Non |
| Tableau de bord et export CSV | Non | Non | Oui | Oui |

## 5. Diagrammes de cas d'utilisation

Deux diagrammes couvrent les 4 acteurs : le premier détaille le citoyen et les fonctions communes à tous les utilisateurs, le second le personnel de la commune et la tâche planifiée. Les numéros des fonctionnalités et des user stories correspondants sont en sections 3 et 9.

### 5.1 Citoyen et fonctions communes

&#91;embedded content: Cas d'utilisation · Citoyen et fonctions communes\]

Le citoyen hérite des cas de l'utilisateur (connexion, profil, notifications). Tout signalement inclut obligatoirement la prise de photos, la localisation et la vérification des doublons ; « Moi aussi » étend cette vérification quand un ticket proche de même catégorie existe.

### 5.2 Personnel de la commune et système

&#91;embedded content: Cas d'utilisation · Administrateur, Agent, Analyste, Planificateur\]

Valider inclut le choix de la sous-catégorie et de la priorité ; marquer un ticket résolu inclut la photo « après ». L'appel au citoyen est partagé entre l'administrateur et l'agent, sous la règle RG-09. Le planificateur (pg\_cron) est l'acteur système de la clôture automatique.

## 6. Besoins fonctionnels détaillés

Les fonctions sont regroupées en 8 modules. Pour chaque fonction : ce que voit l'utilisateur, ce qu'il saisit, ce que fait le système. Les règles chiffrées (délais, distances, limites) sont centralisées en section 7.

### 6.1 Module Authentification et profil (F01–F05)

| Fonction | Comportement attendu |
| --- | --- |
| Démarrage | L'écran de démarrage vérifie la session Supabase enregistrée. Session valide : lecture du profil puis redirection vers l'accueil du rôle. Pas de session : écran d'introduction (première ouverture) ou connexion. |
| Inscription email | Champs : nom complet (2 à 60 caractères), email, mot de passe (8 caractères minimum dont 1 chiffre), confirmation, case « J'accepte les conditions d'utilisation ». Le compte Supabase Auth est créé ; un déclencheur SQL crée la ligne `profiles` avec le rôle `citoyen`. |
| Connexion email | Email + mot de passe. Erreurs affichées sous le champ : identifiants incorrects, compte désactivé, pas de connexion internet. |
| Connexion Google | Bouton « Continuer avec Google » : le paquet `google_sign_in` récupère le jeton Google, transmis à `signInWithIdToken` de Supabase. À la première connexion, le profil est créé avec le nom et la photo du compte Google. |
| Profil | Modifier nom, téléphone (format marocain 06/07 ou +212), quartier (liste des quartiers d'Oujda), avatar (caméra ou galerie). Interrupteur « Autoriser les agents à m'appeler », désactivé tant qu'aucun téléphone n'est renseigné. Interrupteur notifications. |
| Déconnexion | Supprime la session locale et le jeton de notification de l'appareil, retour à la connexion. |
| Suppression du compte | Double confirmation. Une fonction serveur anonymise les signalements de l'utilisateur (auteur retiré, marqués anonymes), supprime son profil et son compte. Les tickets restent visibles et traitables. |
| Compte désactivé | Un agent ou analyste désactivé par l'administrateur est déconnecté à sa prochaine action avec le message « Votre compte a été désactivé ». |
| Navigation par rôle | Citoyen : barre de navigation Accueil (carte) / Mes signalements / Notifications / Profil. Agent : Mes tâches (liste ou carte) / Notifications / Profil. Administrateur : Tickets / Tableau de bord / Gestion / Profil. Analyste : Tableau de bord / Tickets / Profil. |

### 6.2 Module Signalement (F06–F08)

Le signalement se fait sur **un seul formulaire défilant** (décision d'équipe), ouvert par le gros bouton « Signaler » de l'accueil citoyen.

| Ordre | Champ | Obligatoire | Comportement |
| --- | --- | --- | --- |
| 1 | Catégorie | Oui | Grille de 7 icônes colorées (section 7.3). Le citoyen choisit la catégorie ; la sous-catégorie est fixée plus tard par l'administrateur. |
| 2 | Photos | Oui, 1 à 3 | Boutons « Prendre une photo » et « Galerie ». Chaque photo est redimensionnée à 1280 px de côté maximum et compressée en JPEG (qualité 80) avant envoi. Aperçu avec bouton de suppression. |
| 3 | Localisation | Oui | À l'ouverture du formulaire, la permission de localisation est demandée et la position GPS est lue automatiquement. Une mini-carte affiche une épingle déplaçable et l'adresse calculée. Si la permission est refusée ou le GPS indisponible, un champ « Adresse » + liste des quartiers remplace la carte (saisie manuelle). |
| 4 | Précision du lieu | Non | Texte libre, 150 caractères maximum (ex. « devant la pharmacie »). |
| 5 | Description | Non | Texte libre, 500 caractères maximum, compteur affiché. |
| 6 | Urgence ressentie | Oui (défaut : Normale) | Trois choix : Faible, Normale, Urgente (danger). C'est une proposition, confirmée ou corrigée par l'administrateur. |
| 7 | Signaler anonymement | Non | Interrupteur. Si activé, le nom n'est visible ni des autres citoyens, ni des agents, ni des analystes ; l'appel téléphonique est impossible. |

**Envoi.** Le bouton « Envoyer » s'active quand les champs obligatoires sont remplis. À l'appui :

1. Si la position est connue, l'application appelle la fonction `find_nearby_duplicates` (même catégorie, moins de 50 m, ticket ouvert).
2. Si un ou plusieurs tickets sont trouvés, une feuille « Ce problème a peut-être déjà été signalé » les affiche (photo, distance, statut, compteur). Choix : **« C'est le même : Moi aussi »** (le citoyen devient soutien du ticket existant, le compteur augmente, il reçoit les mêmes notifications, aucun nouveau ticket) ou **« Non, c'est un autre problème »** (l'envoi continue).
3. L'application génère l'identifiant du ticket, envoie les photos dans le stockage Supabase, puis appelle la fonction `create_ticket` qui insère le ticket, ses photos et le premier événement d'historique dans une seule transaction.
4. L'écran de confirmation affiche : code du ticket (ex. CC-2026-000184), statut « Soumis », délai cible de la catégorie, bouton « Suivre mon signalement » (ouvre le détail) et bouton « Retour à l'accueil ».

En cas d'échec réseau, le formulaire reste rempli et un message propose de réessayer : rien n'est perdu tant que l'écran est ouvert.

### 6.3 Module Suivi des signalements (F09–F13, F27)

| Fonction | Comportement attendu |
| --- | --- |
| Mes signalements | Liste de cartes : miniature, catégorie, code, badge de statut coloré, date, compteur « Moi aussi ». Filtres : Tous, En cours, Résolus, Clôturés, Rejetés. Un second onglet « Je soutiens » liste les tickets où le citoyen a appuyé « Moi aussi ». Tri du plus récent au plus ancien, actualisation par glissement. |
| Détail du ticket | Carrousel des photos « avant » et « après », statut, priorité, catégorie et sous-catégorie, adresse et mini-carte, compteur, délai cible ou mention « En retard », motif de rejet s'il y a lieu, historique chronologique (date, nouveau statut, rôle de l'acteur, note). Mise à jour en temps réel (Supabase Realtime). |
| Modifier | Possible tant que le ticket n'est ni clôturé ni rejeté : description, précision du lieu, urgence, photos (3 maximum). La catégorie et la position ne sont modifiables qu'au statut Soumis. Chaque modification ajoute un événement « Modifié par le citoyen » à l'historique. |
| Supprimer | Possible uniquement aux statuts Soumis et Validé (avant assignation à un agent). Confirmation obligatoire ; le ticket et ses photos sont effacés. |
| Clôturer (créé par erreur) | Possible à tout statut ouvert. Le ticket passe à Clôturé avec le motif « Signalé par erreur » ; l'agent assigné est prévenu. |
| Confirmer la résolution | Au statut Résolu : « Oui, c'est réparé » passe le ticket à Clôturé et propose une note de 1 à 5 étoiles avec commentaire facultatif. |
| Rouvrir | Au statut Résolu, pendant 7 jours, une seule fois : « Non, le problème persiste » (motif obligatoire) remet le ticket à Assigné chez le même agent. |
| Commentaires (Could) | Fil de messages simple sous le détail, visible par l'auteur, l'agent assigné et l'administrateur. Pas de temps réel exigé. |

### 6.4 Module Carte publique (F14)

Carte OpenStreetMap centrée sur la position de l'utilisateur (Oujda par défaut). Elle affiche les tickets aux statuts Validé, Assigné et En cours, avec un marqueur coloré par catégorie et un filtre par catégorie. Un appui sur un marqueur ouvre un résumé (photo, catégorie, statut, date, compteur) avec le bouton « Moi aussi » pour un citoyen qui n'en est pas l'auteur. Aucune identité d'auteur n'apparaît. Les tickets Soumis ne sont pas affichés tant qu'ils ne sont pas validés, pour éviter d'exposer des signalements abusifs.

### 6.5 Module Administration (F15–F19)

| Fonction | Comportement attendu |
| --- | --- |
| Boîte de réception | Onglets avec compteurs : À valider (Soumis), À assigner (Validé), En traitement (Assigné, En cours), Résolus, En retard. Filtres : catégorie, priorité, quartier, période. Tri par défaut : compteur « Moi aussi » décroissant puis date. |
| Revue d'un ticket | Toutes les informations du détail, plus l'identité de l'auteur (même anonyme, pour la modération) et son téléphone s'il a autorisé l'appel (bouton « Appeler »). |
| Valider | Choix de la sous-catégorie (obligatoire), correction de la catégorie si besoin, priorité finale (pré-remplie à partir de l'urgence ressentie et du compteur, voir 7.4). Option « Valider et assigner » pour enchaîner. |
| Rejeter | Motif obligatoire dans une liste (Doublon, Hors compétence de la commune, Informations insuffisantes, Contenu abusif ou faux) + note facultative visible par le citoyen. |
| Assigner / réassigner | Liste des agents actifs avec leur nombre de tickets ouverts. Réassigner remet le ticket à Assigné et prévient les deux agents. |
| Gérer les catégories | Créer, modifier, activer ou désactiver une catégorie ou sous-catégorie : nom français, nom arabe, icône, couleur, délai cible en heures. Une catégorie utilisée par des tickets ne peut pas être supprimée, seulement désactivée. |
| Gérer les comptes | Liste du personnel. Créer un agent ou un analyste (nom, email, mot de passe provisoire, téléphone) via la fonction serveur `admin-create-user`. Désactiver ou réactiver un compte. |

### 6.6 Module Agent (F20–F22)

| Fonction | Comportement attendu |
| --- | --- |
| Mes tâches | Onglets : À faire (Assigné), En cours, Résolus (7 derniers jours). Tri : en retard d'abord, puis priorité, puis date d'assignation. Chaque carte affiche catégorie, sous-catégorie, adresse, distance depuis l'agent, priorité, temps restant avant le délai cible. |
| Carte des tâches | Les tickets assignés sur une carte, avec la position de l'agent. |
| Détail d'une tâche | Photos, description, précision du lieu, carte. Boutons : « Itinéraire » (ouvre Google Maps sur les coordonnées), « Appeler le citoyen » (visible seulement si autorisé et non anonyme), « Commencer » (passe à En cours), « Ajouter une note ». |
| Marquer résolu | Ouvre la caméra : une photo « après » est obligatoire, note facultative. Le ticket passe à Résolu, l'auteur et les soutiens sont notifiés. |

### 6.7 Module Analyse (F23–F25)

Accessible à l'analyste et à l'administrateur, en lecture seule.

| Fonction | Comportement attendu |
| --- | --- |
| Période | Sélecteur : 7 jours, 30 jours (défaut), 90 jours, dates personnalisées. Filtre par catégorie. |
| Indicateurs | Cartes chiffrées : tickets créés, ouverts, résolus, délai moyen de résolution (heures), part résolue dans le délai cible (%), tickets en retard, total des « Moi aussi ». |
| Graphiques | Tickets par statut (barres), par catégorie (barres horizontales), par quartier (10 premiers), créés et résolus par jour (courbes), note moyenne de satisfaction. |
| Points chauds | Liste des 10 tickets ouverts ayant le plus de « Moi aussi ». |
| Liste des tickets | Tous les tickets en lecture seule, sans identité des auteurs, avec les mêmes filtres que l'administrateur. |
| Export CSV | Exporte les tickets de la période filtrée (code, catégorie, sous-catégorie, statut, priorité, quartier, dates, délai, compteur) et ouvre le partage Android. |
| Carte (Could) | Carte des tickets de la période filtrée. |

### 6.8 Module Notifications (F26)

Chaque changement de statut crée une notification enregistrée en base et envoyée en push (détail des événements et destinataires en section 18). Le centre de notifications liste les notifications, non lues en gras, avec « Tout marquer comme lu » ; un appui ouvre le ticket concerné. Un appui sur une notification push ouvre directement le bon écran.

## 7. Règles de gestion

Les règles ci-dessous sont la référence pour le code et les tests : chaque règle porte un identifiant RG-xx cité dans les user stories et les tests unitaires. Les règles de sécurité sont appliquées côté serveur (RLS et fonctions SQL), les règles de calcul dans la couche domain.

### 7.1 Règles générales

| Code | Règle |
| --- | --- |
| RG-01 | Un compte est obligatoire pour signaler. Un compte créé depuis l'application a toujours le rôle citoyen. |
| RG-02 | Les rôles agent et analyste sont attribués uniquement par l'administrateur ; le rôle administrateur uniquement par l'équipe de développement. Un utilisateur ne peut jamais modifier son propre rôle. |
| RG-03 | Le nombre de signalements par citoyen n'est pas limité. |
| RG-04 | Un signalement contient une catégorie, une localisation (coordonnées GPS ou adresse saisie) et 1 à 3 photos ; la description est facultative (500 caractères maximum). |
| RG-05 | Une adresse saisie manuellement est convertie en coordonnées par géocodage. Si la conversion échoue, le ticket est enregistré sans coordonnées : il n'apparaît pas sur la carte et la détection de doublons ne s'applique pas. |
| RG-06 | Code du ticket : `CC-` + année + `-` + numéro séquentiel sur 6 chiffres (ex. CC-2026-000184), généré par la base de données, unique et non modifiable. |
| RG-07 | Photos : JPEG, 1280 px de côté maximum, compressées avant envoi. 1 à 3 photos « avant » par ticket ; exactement 1 photo « après » pour passer à Résolu. |
| RG-08 | Signalement anonyme : l'identité de l'auteur est masquée pour les autres citoyens, les agents et les analystes ; seul l'administrateur la voit, pour la modération. Un ticket anonyme ne permet pas l'appel téléphonique. |
| RG-09 | Un agent ou un administrateur ne peut appeler l'auteur que si celui-ci a renseigné un téléphone, activé « Autoriser les agents à m'appeler » et n'a pas signalé anonymement. |
| RG-10 | Un ticket est « ouvert » aux statuts Soumis, Validé, Assigné et En cours. |

### 7.2 Règles du cycle de vie

| Code | Règle |
| --- | --- |
| RG-11 | Seules les transitions de la section 8 sont autorisées ; toute autre est refusée par la fonction `change_ticket_status`. |
| RG-12 | Chaque changement de statut crée une ligne d'historique (`ticket_events`) avec l'ancien statut, le nouveau, l'acteur, la date et la note éventuelle. |
| RG-13 | Valider exige une sous-catégorie et une priorité finale. Rejeter exige un motif choisi dans la liste RG-20. |
| RG-14 | Un ticket assigné a exactement un agent. Seul l'agent assigné (ou l'administrateur) peut le passer à En cours ou Résolu. |
| RG-15 | Le citoyen peut modifier son ticket tant qu'il n'est ni clôturé ni rejeté ; la catégorie et la position ne sont modifiables qu'au statut Soumis. |
| RG-16 | Le citoyen peut supprimer son ticket uniquement aux statuts Soumis et Validé (avant assignation). |
| RG-17 | Le citoyen peut clôturer son ticket à tout statut ouvert avec le motif « Signalé par erreur ». |
| RG-18 | Après Résolu, le citoyen peut confirmer (→ Clôturé) ou rouvrir une seule fois dans les 7 jours (→ Assigné, même agent, motif obligatoire). |
| RG-19 | Un ticket Résolu depuis plus de 7 jours sans réponse est clôturé automatiquement (tâche pg\_cron exécutée toutes les heures). |
| RG-20 | Motifs de rejet : Doublon, Hors compétence de la commune, Informations insuffisantes, Contenu abusif ou faux. |
| RG-21 | La note de satisfaction (1 à 5) n'est possible qu'une fois, par l'auteur, après clôture suivant une résolution. |

### 7.3 Catégories initiales

Un seul administrateur gère toutes les catégories (pas de services distincts). Le citoyen choisit la catégorie ; l'administrateur fixe la sous-catégorie à la validation. Les catégories sont stockées en base et modifiables (F18).

| Catégorie | Sous-catégories | Priorité par défaut | Délai cible |
| --- | --- | --- | --- |
| Éclairage public | Lampadaire éteint, Lampadaire qui clignote, Poteau endommagé, Câble apparent | Moyenne | 72 h |
| Eau et assainissement | Fuite d'eau, Canalisation cassée, Égout bouché, Regard ouvert ou cassé | Haute | 24 h |
| Voirie | Nid-de-poule, Trottoir dégradé, Chaussée affaissée | Moyenne | 168 h (7 jours) |
| Propreté | Dépôt sauvage, Conteneur plein, Conteneur cassé | Basse | 48 h |
| Signalisation | Feu tricolore en panne, Panneau tombé, Marquage effacé | Haute | 48 h |
| Espaces verts | Arbre tombé ou dangereux, Espace vert dégradé | Moyenne | 168 h (7 jours) |
| Autre | Précisée par l'administrateur | Basse | 168 h (7 jours) |

### 7.4 Priorité, délai et retard

| Code | Règle |
| --- | --- |
| RG-22 | Quatre niveaux de priorité : Basse, Moyenne, Haute, Critique. |
| RG-23 | Priorité suggérée = priorité par défaut de la catégorie, +1 niveau si l'urgence ressentie est « Urgente », −1 niveau si elle est « Faible », +1 niveau si le compteur « Moi aussi » atteint 5 ; bornée entre Basse et Critique. L'administrateur confirme ou change cette suggestion à la validation. |
| RG-24 | Échéance = date de création + délai cible de la catégorie. Un ticket ouvert dont l'échéance est dépassée est « En retard » (badge rouge pour l'administrateur et l'agent). |
| RG-25 | Un ticket « résolu dans le délai » est un ticket dont la date de résolution est antérieure ou égale à son échéance. |

### 7.5 Doublons et « Moi aussi »

| Code | Règle |
| --- | --- |
| RG-26 | Un ticket est un doublon potentiel s'il a la même catégorie, est ouvert (RG-10) et se trouve à 50 m ou moins (calcul PostGIS `ST_DWithin`). |
| RG-27 | « Moi aussi » ajoute le citoyen aux soutiens du ticket : une seule fois par citoyen et par ticket, impossible sur son propre ticket. Le compteur = nombre de soutiens + 1 (l'auteur). |
| RG-28 | Les soutiens reçoivent les mêmes notifications de statut que l'auteur et voient le ticket dans l'onglet « Je soutiens ». Un soutien peut être retiré tant que le ticket est ouvert. |
| RG-29 | Le compteur alimente la priorité suggérée (RG-23), le tri de la boîte de réception et l'indicateur « Points chauds » de l'analyste. |

## 8. Cycle de vie du ticket

Un ticket a toujours exactement un statut parmi sept. Les quatre premiers forment l'état composite « Ouvert » (RG-10), depuis lequel le citoyen peut clôturer un ticket créé par erreur ; Clôturé et Rejeté sont définitifs.

&#91;embedded content: Diagramme d'états-transitions du ticket · 7 statuts\]

La matrice ci-dessous est la référence unique : elle est codée deux fois, dans `TicketStatusPolicy` (domain, pour afficher les bons boutons) et dans `change_ticket_status` (SQL, pour refuser toute requête non autorisée).

| # | De | Vers | Action | Acteur | Condition | Effets |
| --- | --- | --- | --- | --- | --- | --- |
| T1 | — | Soumis | Créer | Citoyen | Catégorie, localisation, 1 à 3 photos | Code généré, échéance calculée, administrateurs notifiés |
| T2 | Soumis | Validé | Valider | Administrateur | Sous-catégorie et priorité renseignées | `validated_at`, auteur et soutiens notifiés |
| T3 | Soumis | Rejeté | Rejeter | Administrateur | Motif de la liste RG-20 | Auteur notifié avec le motif |
| T4 | Validé | Assigné | Assigner | Administrateur | Agent actif | `assigned_at`, agent, auteur et soutiens notifiés |
| T5 | Assigné | Assigné | Réassigner | Administrateur | Autre agent actif | Ancien et nouvel agent notifiés |
| T6 | Assigné | En cours | Commencer | Agent assigné ou administrateur | — | Auteur et soutiens notifiés |
| T7 | En cours | Résolu | Résoudre | Agent assigné ou administrateur | Photo « après » jointe | `resolved_at`, auteur et soutiens notifiés |
| T8 | Résolu | Clôturé | Confirmer | Citoyen auteur | — | `closed_at`, `close_reason = confirme`, note proposée |
| T9 | Résolu | Clôturé | Clôture automatique | Système (pg\_cron) | Résolu depuis plus de 7 jours | `close_reason = auto`, auteur notifié |
| T10 | Résolu | Assigné | Rouvrir | Citoyen auteur | Moins de 7 jours après résolution, `reopen_count = 0`, motif | `reopen_count = 1`, agent et administrateurs notifiés |
| T11 | Soumis, Validé, Assigné, En cours | Clôturé | Clôturer (erreur) | Citoyen auteur | — | `close_reason = erreur`, agent assigné notifié |
| T12 | Soumis, Validé | (supprimé) | Supprimer | Citoyen auteur | Aucun agent assigné | Ticket, photos et historique effacés |

## 9. User stories et critères d'acceptation

27 user stories couvrent toutes les fonctionnalités Must et Should. Format : « En tant que \[acteur\], je veux \[action\] afin de \[bénéfice\] ». Une story est terminée quand tous ses critères sont vérifiés sur un vrai téléphone Android. Chaque story devient une issue GitHub portant son identifiant.

### 9.1 Citoyen

| ID | User story | Critères d'acceptation | Priorité | Réf. |
| --- | --- | --- | --- | --- |
| US-01 | En tant que citoyen, je veux créer un compte avec mon email afin de pouvoir signaler des problèmes. | (1) Mot de passe de moins de 8 caractères ou sans chiffre : message sous le champ. (2) Email déjà utilisé : message explicite. (3) Après inscription, j'arrive sur l'accueil citoyen. (4) Mon profil existe avec le rôle citoyen. | Must | F01, RG-01 |
| US-02 | En tant que citoyen, je veux me connecter avec mon compte Google afin de ne pas créer de mot de passe. | (1) Le sélecteur de compte Google s'ouvre. (2) À la première connexion, mon nom et ma photo Google remplissent mon profil. (3) Annuler le sélecteur me laisse sur l'écran de connexion sans erreur. | Must | F02 |
| US-03 | En tant que citoyen, je veux compléter mon profil et autoriser les appels afin que l'agent puisse me joindre si besoin. | (1) Téléphone au format 06/07 ou +212, sinon erreur. (2) L'interrupteur d'appel est inactif sans téléphone. (3) Les changements sont visibles après redémarrage. | Must | F03, RG-09 |
| US-04 | En tant que citoyen, je veux supprimer mon compte afin de retirer mes données personnelles. | (1) Double confirmation. (2) Je suis déconnecté et ne peux plus me reconnecter. (3) Mes tickets restent visibles, marqués anonymes. | Should | F04 |
| US-05 | En tant que citoyen, je veux choisir une catégorie et joindre des photos afin que la commune comprenne le problème sans se déplacer. | (1) Photo par caméra ou galerie. (2) 3 photos maximum, la 4e est refusée avec un message. (3) « Envoyer » reste inactif sans catégorie ou sans photo. (4) Chaque photo envoyée mesure 1280 px maximum. | Must | F06, RG-04, RG-07 |
| US-06 | En tant que citoyen, je veux que ma position soit remplie automatiquement afin de ne pas chercher l'adresse. | (1) La position et l'adresse s'affichent sans action de ma part. (2) Déplacer l'épingle met l'adresse à jour. (3) Permission refusée ou GPS coupé : un champ adresse et une liste de quartiers apparaissent. | Must | F06, RG-05 |
| US-07 | En tant que citoyen, je veux signaler anonymement afin de ne pas exposer mon nom. | (1) Mon nom n'apparaît ni sur la carte ni chez l'agent. (2) Le bouton « Appeler » n'apparaît pas chez l'agent. (3) Je vois toujours le ticket dans « Mes signalements ». | Must | F06, RG-08 |
| US-08 | En tant que citoyen, je veux être averti si le problème est déjà signalé afin d'appuyer « Moi aussi » au lieu de créer un doublon. | (1) Un ticket ouvert de même catégorie à 50 m ou moins est proposé avec photo et distance. (2) « Moi aussi » augmente le compteur de 1 et ne crée pas de ticket. (3) « C'est un autre problème » crée le ticket. (4) Mon propre ticket ne m'est jamais proposé. | Must | F07, RG-26, RG-27 |
| US-09 | En tant que citoyen, je veux une confirmation après l'envoi afin de savoir que mon signalement est enregistré. | (1) L'écran montre le code CC-AAAA-NNNNNN, le statut Soumis et le délai cible. (2) « Suivre mon signalement » ouvre le détail. | Must | F08, RG-06 |
| US-10 | En tant que citoyen, je veux voir la liste de mes signalements afin de suivre leur avancement. | (1) Les tickets sont triés du plus récent au plus ancien. (2) Les filtres par statut fonctionnent. (3) L'onglet « Je soutiens » liste mes « Moi aussi ». | Must | F09 |
| US-11 | En tant que citoyen, je veux voir le détail et l'historique d'un ticket afin de savoir qui fait quoi et quand. | (1) Chaque changement de statut apparaît avec sa date. (2) Un changement fait par l'administrateur s'affiche sans recharger l'écran. (3) Le motif de rejet est visible. | Must | F10, RG-12 |
| US-12 | En tant que citoyen, je veux modifier, supprimer ou clôturer mon signalement afin de corriger une erreur. | (1) Les boutons n'apparaissent qu'aux statuts autorisés (RG-15 à RG-17). (2) Supprimer demande une confirmation. (3) Chaque modification apparaît dans l'historique. | Must | F11 |
| US-13 | En tant que citoyen, je veux confirmer la réparation ou rouvrir le ticket afin que le problème soit vraiment réglé. | (1) Au statut Résolu, je vois la photo « après ». (2) Confirmer → Clôturé + note 1 à 5. (3) Rouvrir exige un motif et n'est possible qu'une fois en 7 jours. | Should | F12, RG-18, RG-21 |
| US-14 | En tant que citoyen, je veux voir les incidents en cours autour de moi afin de savoir ce qui est déjà signalé. | (1) Seuls les tickets Validé, Assigné, En cours apparaissent. (2) Filtre par catégorie. (3) Aucun nom d'auteur. | Should | F14 |
| US-15 | En tant que citoyen, je veux être notifié à chaque changement de statut afin de ne pas devoir vérifier moi-même. | (1) Notification reçue application fermée. (2) L'appui ouvre le ticket. (3) La notification figure dans le centre de notifications. | Must | F26 |

### 9.2 Administrateur

| ID | User story | Critères d'acceptation | Priorité | Réf. |
| --- | --- | --- | --- | --- |
| US-16 | En tant qu'administrateur, je veux une boîte de réception par statut afin de traiter les signalements dans l'ordre. | (1) Onglets avec compteurs. (2) Filtres catégorie, priorité, quartier, période. (3) Tri par compteur puis date. | Must | F15 |
| US-17 | En tant qu'administrateur, je veux valider un ticket avec une priorité pré-calculée afin de décider vite et de façon cohérente. | (1) Sous-catégorie obligatoire. (2) La priorité proposée respecte RG-23. (3) L'auteur et les soutiens sont notifiés. | Must | F16, RG-13, RG-23 |
| US-18 | En tant qu'administrateur, je veux rejeter un ticket avec un motif afin que le citoyen comprenne la décision. | (1) Motif obligatoire parmi la liste RG-20. (2) Le citoyen voit le motif et la note. | Must | F16, RG-20 |
| US-19 | En tant qu'administrateur, je veux assigner un ticket à un agent afin qu'il soit traité sur le terrain. | (1) La liste montre les agents actifs et leur nombre de tickets ouverts. (2) L'agent reçoit une notification. (3) Réassigner prévient l'ancien et le nouvel agent. | Must | F17, RG-14 |
| US-20 | En tant qu'administrateur, je veux gérer les catégories afin d'adapter l'application aux besoins de la commune. | (1) Créer, modifier, désactiver. (2) Une catégorie utilisée ne peut pas être supprimée. (3) Une catégorie désactivée disparaît du formulaire citoyen. | Should | F18 |
| US-21 | En tant qu'administrateur, je veux créer les comptes des agents et analystes afin de contrôler qui accède aux données. | (1) Le compte créé peut se connecter avec le mot de passe provisoire. (2) Un compte désactivé ne peut plus agir. (3) Un citoyen ne peut pas appeler cette fonction (refus serveur). | Must | F19, RG-02 |

### 9.3 Agent

| ID | User story | Critères d'acceptation | Priorité | Réf. |
| --- | --- | --- | --- | --- |
| US-22 | En tant qu'agent, je veux voir mes tâches triées par urgence afin de commencer par le plus important. | (1) Les tickets en retard sont en tête avec un badge rouge. (2) Je ne vois que les tickets qui me sont assignés. (3) Vue liste et vue carte. | Must | F20, RG-24 |
| US-23 | En tant qu'agent, je veux ouvrir l'itinéraire et appeler le citoyen afin de trouver le lieu exact. | (1) « Itinéraire » ouvre Google Maps sur les coordonnées. (2) « Appeler » n'apparaît que si RG-09 est respectée et ouvre le composeur téléphonique. | Should | F22, RG-09 |
| US-24 | En tant qu'agent, je veux marquer un ticket résolu avec une photo afin de prouver l'intervention. | (1) « Commencer » passe le ticket à En cours. (2) « Résolu » est impossible sans photo « après ». (3) L'auteur et les soutiens sont notifiés. | Must | F21, RG-07 |

### 9.4 Analyste et système

| ID | User story | Critères d'acceptation | Priorité | Réf. |
| --- | --- | --- | --- | --- |
| US-25 | En tant qu'analyste, je veux un tableau de bord sur une période afin de mesurer l'efficacité du service. | (1) Indicateurs et graphiques de la section 6.7. (2) Changer la période met tout à jour. (3) Aucun nom d'auteur visible. | Must | F23 |
| US-26 | En tant qu'analyste, je veux exporter les tickets en CSV afin de les analyser dans un tableur. | (1) Le fichier contient les colonnes de 6.7. (2) Il s'ouvre dans Excel ou Google Sheets avec les accents corrects (UTF-8). | Should | F25 |
| US-27 | En tant que système, je clôture les tickets résolus depuis 7 jours afin que les statistiques restent justes. | (1) Un ticket Résolu depuis plus de 7 jours passe à Clôturé dans l'heure. (2) L'historique indique « Clôture automatique ». | Should | F13, RG-19 |

## 10. Besoins non fonctionnels

Ces exigences sont mesurables sur un téléphone Android de milieu de gamme connecté en 4G ; elles servent de critères de recette avec les user stories.

| Code | Domaine | Exigence |
| --- | --- | --- |
| BNF-01 | Plateforme | Android 7.0 (API 24) minimum ; APK release signé. Testé sur les deux téléphones Android de l'équipe (Hajar, Moussaoui) et sur un émulateur. |
| BNF-02 | Performance | Démarrage à froid jusqu'à l'accueil en moins de 3 s ; listes de 50 tickets fluides (pagination par 20) ; envoi d'un signalement avec 3 photos en moins de 10 s en 4G. |
| BNF-03 | Ergonomie | Signalement complet en moins de 60 s ; zones tactiles de 48 dp minimum ; icône + texte sur chaque action importante ; contraste conforme WCAG AA (4,5:1 pour le texte). |
| BNF-04 | Responsive | Affichage correct de 360 dp à 600 dp de largeur, en portrait ; aucun texte coupé avec la taille de police système agrandie à 130 %. |
| BNF-05 | Langue | Interface en français. Textes externalisés dans des fichiers ARB dès le départ pour permettre l'arabe (F29) sans réécrire les écrans. |
| BNF-06 | Disponibilité | Connexion internet requise (pas de mode hors ligne). Chaque écran gère trois états : chargement, vide, erreur avec bouton « Réessayer ». |
| BNF-07 | Sécurité | Toutes les règles d'accès sont appliquées par les politiques RLS Supabase ; aucune clé secrète (service role) dans l'application ; communications HTTPS uniquement. |
| BNF-08 | Confidentialité | Données personnelles minimales (section 19) ; identité masquée selon RG-08 ; suppression du compte possible. |
| BNF-09 | Maintenabilité | Architecture data / domain / presentation par fonctionnalité ; `flutter analyze` sans erreur ; code formaté avec `dart format` ; nommage en anglais dans le code, interface en français. |
| BNF-10 | Testabilité | Les règles RG-11, RG-15 à RG-18, RG-23 et RG-24 sont dans la couche domain, en Dart pur, et couvertes par des tests unitaires. |
| BNF-11 | Coût | Aucun service payant : offre gratuite de Supabase, Firebase Cloud Messaging (gratuit), tuiles OpenStreetMap. |
| BNF-12 | Traçabilité | Chaque action sur un ticket est historisée (qui, quoi, quand) ; aucune suppression d'historique sauf suppression du ticket par son auteur (RG-16). |

## 11. Inventaire des écrans et navigation

L'application compte **27 écrans** (dont 6 feuilles modales) : 6 communs, 8 citoyen, 7 administrateur, 3 agent, 3 analyste. Chaque écran a une maquette Figma portant le même identifiant (E01…E27) et un responsable de développement (section 21).

| ID | Écran | Rôle | Contenu principal | Accès depuis | Priorité |
| --- | --- | --- | --- | --- | --- |
| E01 | Démarrage | Tous | Logo, vérification de session et du rôle | Lancement | Must |
| E02 | Introduction | Tous | 3 pages : signaler, suivre, notifications ; explication des permissions caméra, position, notifications | E01 (première ouverture) | Should |
| E03 | Connexion | Tous | Email, mot de passe, « Continuer avec Google », lien vers l'inscription | E01, E02 | Must |
| E04 | Inscription | Citoyen | Nom, email, mot de passe, confirmation, conditions | E03 | Must |
| E05 | Profil et paramètres | Tous | Infos du profil, avatar, autorisation d'appel, notifications, déconnexion, suppression du compte | Onglet Profil | Must |
| E06 | Centre de notifications | Citoyen, agent | Liste des notifications, non lues en gras | Onglet Notifications | Should |
| E07 | Accueil citoyen | Citoyen | Carte des incidents en cours, filtre par catégorie, bouton « Signaler » | Onglet Accueil | Must |
| E08 | Formulaire de signalement | Citoyen | Catégorie, photos, localisation, précision, description, urgence, anonymat | E07 | Must |
| E09 | Déjà signalé ? (feuille) | Citoyen | Tickets proches de même catégorie, « Moi aussi » ou « Autre problème » | E08 | Must |
| E10 | Confirmation | Citoyen | Code, statut, délai cible, « Suivre mon signalement » | E08 | Must |
| E11 | Mes signalements | Citoyen | Onglets « Mes tickets » et « Je soutiens », filtres de statut | Onglet Mes signalements | Must |
| E12 | Détail du ticket | Citoyen | Photos, statut, carte, historique, actions selon le statut | E10, E11, E06, E07 | Must |
| E13 | Modifier le signalement | Citoyen | Champs modifiables selon RG-15 | E12 | Must |
| E14 | Confirmer ou rouvrir (feuille) | Citoyen | « C'est réparé » + note, ou « Le problème persiste » + motif | E12 | Should |
| E15 | Boîte de réception | Administrateur | Onglets par statut avec compteurs, filtres | Onglet Tickets | Must |
| E16 | Revue du ticket | Administrateur | Détail complet + identité + actions Valider, Rejeter, Assigner, Appeler | E15 | Must |
| E17 | Valider (feuille) | Administrateur | Sous-catégorie, priorité suggérée modifiable, « Valider et assigner » | E16 | Must |
| E18 | Rejeter (feuille) | Administrateur | Motif, note | E16 | Must |
| E19 | Assigner (feuille) | Administrateur | Agents actifs et leur charge | E16, E17 | Must |
| E20 | Catégories | Administrateur | Liste, création et modification des catégories et sous-catégories | Onglet Gestion | Should |
| E21 | Comptes du personnel | Administrateur | Liste des agents et analystes, création, désactivation | Onglet Gestion | Must |
| E22 | Mes tâches | Agent | Onglets À faire / En cours / Résolus, bascule liste ou carte | Onglet Mes tâches | Must |
| E23 | Détail de la tâche | Agent | Photos, lieu, Itinéraire, Appeler, Commencer, Note | E22, E06 | Must |
| E24 | Résolution | Agent | Photo « après » obligatoire, note | E23 | Must |
| E25 | Tableau de bord | Analyste, administrateur | Période, indicateurs, graphiques, points chauds | Onglet Tableau de bord | Must |
| E26 | Liste des tickets (lecture) | Analyste | Filtres, détail sans identité, bouton « Exporter en CSV » | Onglet Tickets | Must |
| E27 | Carte d'analyse | Analyste | Tickets de la période sur la carte | E25 | Could |

### Navigation par rôle

La navigation utilise `go_router` avec une redirection globale : sans session → E03 ; avec session → route d'accueil du rôle. Un utilisateur qui tente d'ouvrir une route d'un autre rôle est renvoyé vers son accueil.

| Rôle | Barre de navigation (onglets) | Écran d'accueil |
| --- | --- | --- |
| Citoyen | Accueil · Mes signalements · Notifications · Profil | E07 |
| Agent | Mes tâches · Notifications · Profil | E22 |
| Administrateur | Tickets · Tableau de bord · Gestion · Profil | E15 |
| Analyste | Tableau de bord · Tickets · Profil | E25 |

## 12. Charte graphique et design system

CityCare doit inspirer confiance comme un service public tout en restant simple pour des citoyens peu habitués aux applications : une couleur principale sarcelle, un orange réservé à l'action « Signaler », des couleurs de statut fixes et de grands boutons avec icône et texte. Le thème Flutter (Material 3) et les composants communs sont codés une seule fois dans `lib/core/design_system/` par Yassine ; personne ne code de couleur ou de taille en dur dans un écran.

### 12.1 Couleurs

| Jeton | Hex | Usage |
| --- | --- | --- |
| `primary` | #0F5C63 | Barre d'application, boutons principaux, liens, onglet actif |
| `accent` | #C2410C | Bouton « Signaler » uniquement (contraste 5:1 avec le blanc) |
| `background` | #F7F9FA | Fond des écrans |
| `surface` | #FFFFFF | Cartes, feuilles, champs |
| `textPrimary` | #1D262B | Texte principal |
| `textSecondary` | #5B6770 | Texte secondaire, légendes |
| `border` | #DCE3E6 | Bordures, séparateurs |
| `error` | #C0392B | Erreurs, retard, rejet |
| `success` | #2E7D4F | Succès, résolu |

### 12.2 Couleurs de statut et de priorité

Un badge de statut = texte et icône dans la couleur du statut sur un fond de la même couleur à 12 % d'opacité. Ces couleurs sont identiques sur tous les écrans, la carte et les graphiques.

| Statut | Couleur | Icône |
| --- | --- | --- |
| Soumis | #5B6770 (gris) | `schedule` |
| Validé | #2F6FB5 (bleu) | `verified` |
| Assigné | #6B46A8 (violet) | `assignment_ind` |
| En cours | #B45309 (orange foncé) | `engineering` |
| Résolu | #2E7D4F (vert) | `task_alt` |
| Clôturé | #1D262B (anthracite) | `lock` |
| Rejeté | #C0392B (rouge) | `block` |

| Priorité | Couleur |
| --- | --- |
| Basse | #5B6770 |
| Moyenne | #2F6FB5 |
| Haute | #B45309 |
| Critique | #C0392B |

### 12.3 Catégories

| Catégorie | Icône Material Symbols | Couleur du marqueur |
| --- | --- | --- |
| Éclairage public | `lightbulb` | #D19A00 |
| Eau et assainissement | `water_drop` | #1E6FBF |
| Voirie | `add_road` | #6D4C41 |
| Propreté | `delete` | #3D8B40 |
| Signalisation | `traffic` | #D32F2F |
| Espaces verts | `park` | #2E6B30 |
| Autre | `more_horiz` | #616161 |

### 12.4 Typographie, espacements, formes

| Élément | Valeur |
| --- | --- |
| Police | Inter (latin) via `google_fonts` ; Noto Kufi Arabic pour l'arabe (F29) |
| Titre d'écran | 22 / 28, semi-gras |
| Titre de section | 18 / 24, semi-gras |
| Sous-titre, boutons | 16 / 24, semi-gras |
| Texte courant | 14 / 20, normal |
| Légende, badges | 12 / 16, moyen |
| Espacements | Grille de 4 : 4, 8, 12, 16, 24, 32 ; marge d'écran 16 |
| Rayons | Cartes 12, champs et puces 8, bouton flottant 28 |
| Élévation | Interface plate : bordure 1 px `border`, ombre uniquement sur le bouton « Signaler » et les feuilles |
| Icônes | Material Symbols Rounded, 24 dp |
| Zones tactiles | 48 dp minimum |

### 12.5 Composants communs

| Composant Flutter | Rôle | Utilisé dans |
| --- | --- | --- |
| `CcButton` | Bouton principal, secondaire, texte, destructif ; état chargement | Tous |
| `CcTextField` | Champ avec libellé, aide, compteur, erreur | Formulaires |
| `StatusBadge` | Badge de statut (12.2) | Cartes, détails |
| `PriorityChip` | Puce de priorité | Administrateur, agent |
| `CategoryIcon` | Icône ronde colorée de catégorie | Formulaire, cartes, carte |
| `TicketCard` | Carte de ticket (miniature, catégorie, code, statut, date, compteur) | Listes |
| `PhotoPickerField` | Sélection, aperçu, suppression de 1 à 3 photos | E08, E13, E24 |
| `LocationPickerField` | Mini-carte avec épingle + bascule adresse manuelle | E08, E13 |
| `StatusTimeline` | Historique vertical des événements | E12, E16, E23 |
| `KpiCard` | Indicateur chiffré avec libellé | E25 |
| `EmptyState`, `ErrorState`, `LoadingList` | États vide, erreur avec « Réessayer », chargement (squelettes) | Tous |
| `ConfirmDialog`, `CcBottomSheet` | Confirmation et feuilles modales | Actions sensibles |

### 12.6 Organisation du fichier Figma

Pages : Couverture · Design system (couleurs, typographie, composants avec variantes) · Commun (E01–E06) · Citoyen (E07–E14) · Administrateur (E15–E21) · Agent (E22–E24) · Analyste (E25–E27) · Prototype (parcours cliquables : signalement complet, traitement administrateur, résolution agent). Cadres en 360 × 800. Le prototype Figma fait partie des livrables (section 23).

## 13. Architecture technique

CityCare est une application Flutter en trois couches (presentation, domain, data) qui parle directement à Supabase ; il n'y a pas de serveur à héberger. La logique sensible (rôles, transitions de statut, création de comptes, envoi des notifications) s'exécute côté Supabase, dans des fonctions SQL et des Edge Functions, pour qu'aucune règle ne dépende de l'interface.

### 13.1 Vue d'ensemble

&#91;embedded content: Architecture · application Flutter, Supabase et services externes\]

La couche domain (en couleur) ne dépend de rien : presentation l'appelle, data l'implémente. Les seules opérations qui exigent une clé secrète (créer un compte avec un rôle, supprimer un compte, envoyer un push) passent par les Edge Functions.

| Brique | Technologie | Rôle dans CityCare |
| --- | --- | --- |
| Application mobile | Flutter / Dart, Material 3 | Interface des 4 rôles, 27 écrans |
| Gestion d'état | Riverpod | État des écrans, injection des dépendances, états chargement / erreur (`AsyncValue`) |
| Navigation | go\_router | Routes par rôle, redirection selon la session |
| Authentification | Supabase Auth | Email + mot de passe, Google (jeton Google échangé par `signInWithIdToken`) |
| Base de données | Supabase PostgreSQL + extension PostGIS | Données métier, calcul de distance pour les doublons, statistiques |
| Sécurité des données | Row Level Security (RLS) + fonctions SQL `security definer` | Chaque rôle ne lit et n'écrit que ce que la matrice 4.2 autorise |
| Fichiers | Supabase Storage | Photos des tickets (privées, URL signées), avatars |
| Temps réel | Supabase Realtime | Mise à jour en direct du détail d'un ticket et des listes |
| Fonctions serveur | Supabase Edge Functions (TypeScript, Deno) | `admin-create-user`, `delete-account`, `send-push` |
| Tâches planifiées | pg\_cron | Clôture automatique horaire (RG-19) |
| Notifications push | Firebase Cloud Messaging (projet Firebase gratuit, messagerie uniquement) | Livraison des notifications sur Android |
| Cache local | SQLite (`sqflite`) | Catégories et derniers tickets consultés (F28) |
| Carte | flutter\_map + tuiles OpenStreetMap | Carte publique, carte agent, mini-carte du formulaire |

### 13.2 Les trois couches

| Couche | Contenu | Règle | Exemple |
| --- | --- | --- | --- |
| Presentation | Écrans, widgets, contrôleurs Riverpod (`Notifier` / `AsyncNotifier`) | Ne connaît ni Supabase ni SQLite ; appelle uniquement des cas d'utilisation | `ReportFormScreen`, `ReportFormController` |
| Domain | Entités, énumérations, règles métier, cas d'utilisation, interfaces de dépôts | Dart pur : aucun import Flutter ni Supabase ; c'est ici que vivent les tests unitaires | `Ticket`, `TicketStatus`, `TicketStatusPolicy.canTransition()`, `CreateTicket` |
| Data | Modèles JSON, sources de données (Supabase, SQLite), implémentations des dépôts | Convertit les modèles en entités ; traduit les erreurs techniques en `Failure` | `TicketRemoteDataSource`, `TicketRepositoryImpl` |

Parcours d'un appel : écran → contrôleur → cas d'utilisation → interface de dépôt (domain) → implémentation (data) → source de données → Supabase. Les dépendances pointent toujours vers domain, jamais l'inverse.

### 13.3 Arborescence du projet

```text
citycare/
├── lib/
│   ├── main.dart                  # init Supabase, Firebase, cache, runApp
│   ├── app/                       # app.dart, router.dart, env.dart
│   ├── core/
│   │   ├── design_system/         # thème, couleurs, composants communs (section 12)
│   │   ├── errors/                # Failure, mapping des exceptions
│   │   ├── services/              # location, image, push, local_cache (SQLite)
│   │   └── utils/                 # validateurs, formats de date, constantes
│   ├── features/
│   │   ├── auth/                  # data/ domain/ presentation/
│   │   ├── report/                # formulaire, doublons, confirmation
│   │   ├── tickets/               # mes signalements, détail, historique, modification
│   │   ├── public_map/            # carte des incidents
│   │   ├── admin/                 # boîte de réception, validation, assignation, gestion
│   │   ├── agent/                 # tâches, résolution
│   │   ├── analytics/             # tableau de bord, export CSV
│   │   └── notifications/         # centre de notifications
│   └── l10n/                      # app_fr.arb, app_ar.arb
├── supabase/
│   ├── migrations/                # schéma, RLS, fonctions, déclencheurs (SQL versionné)
│   ├── functions/                 # admin-create-user, delete-account, send-push
│   └── seed.sql                   # catégories, quartiers, comptes et tickets de démo
├── test/                          # même arborescence que lib/
└── env.example.json               # SUPABASE_URL, SUPABASE_ANON_KEY (jamais la service role)
```

Chaque dossier de `features/` contient `data/`, `domain/` et `presentation/`. Les clés sont passées à la compilation avec `--dart-define-from-file=env.json` ; le fichier `env.json` est ignoré par Git.

### 13.4 Paquets Flutter

Versions stables au moment du démarrage, figées par `pubspec.lock` et identiques pour toute l'équipe.

| Paquet | Usage |
| --- | --- |
| `supabase_flutter` | Auth, base, stockage, temps réel, appel des Edge Functions |
| `flutter_riverpod` | Gestion d'état et injection |
| `go_router` | Navigation et redirections par rôle |
| `google_sign_in` | Connexion Google |
| `image_picker`, `flutter_image_compress` | Photos (caméra, galerie) et compression |
| `geolocator`, `geocoding` | Position GPS, permissions, adresse ↔ coordonnées |
| `flutter_map`, `latlong2` | Cartes OpenStreetMap |
| `url_launcher` | Appel téléphonique (`tel:`), itinéraire Google Maps |
| `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | Notifications push et affichage au premier plan |
| `fl_chart` | Graphiques du tableau de bord |
| `cached_network_image` | Affichage et cache des photos |
| `sqflite`, `path` | Cache local SQLite |
| `intl`, `flutter_localizations` | Formats de date, traductions |
| `uuid` | Identifiant du ticket généré avant l'envoi des photos |
| `csv`, `share_plus`, `path_provider` | Export CSV et partage |
| `freezed`, `json_serializable`, `build_runner` (dev) | Entités immuables et modèles JSON |
| `flutter_test`, `mocktail`, `flutter_lints` (dev) | Tests et qualité du code |

## 14. Diagramme de classes

Le modèle du domaine compte 8 classes et 7 énumérations, écrites en Dart pur dans `lib/features/*/domain/entities/`. Il correspond à la base de données de la section 17, avec des noms en camelCase côté Dart et en snake\_case côté SQL.

### 14.1 Modèle du domaine

&#91;embedded content: Diagramme de classes du domaine · 8 classes, 7 énumérations\]

Le losange plein indique une composition : les photos et l'historique n'existent pas sans leur ticket et sont supprimés avec lui. `GeoPoint` est un objet valeur (latitude, longitude). « soutient » est l'association plusieurs-à-plusieurs portée par la table `ticket_supports`.

### 14.2 Services du domaine, cas d'utilisation et dépôts

Les règles de gestion sont des classes sans dépendance, testées unitairement. Les cas d'utilisation orchestrent une action ; ils ne dépendent que des interfaces de dépôts, implémentées dans la couche data.

| Classe | Couche | Stéréotype | Méthodes principales | Règles |
| --- | --- | --- | --- | --- |
| `TicketStatusPolicy` | domain | service | `canTransition(from, to, role, ticket) : bool` ; `allowedActions(ticket, user) : Set<TicketAction>` | RG-11, RG-14 à RG-18 |
| `PrioritySuggester` | domain | service | `suggest(category, urgency, supportersCount) : Priority` | RG-23 |
| `DueDateCalculator` | domain | service | `dueAt(createdAt, slaHours) : DateTime` ; `isOverdue(ticket, now) : bool` | RG-24, RG-25 |
| `AuthRepository` | domain | interface | `signUp`, `signInWithEmail`, `signInWithGoogle`, `signOut`, `currentUser`, `updateProfile`, `deleteAccount` | RG-01 |
| `TicketRepository` | domain | interface | `createTicket(draft, photos)`, `findNearbyDuplicates(categoryId, point)`, `support(id)`, `changeStatus(id, action)`, `updateByReporter`, `delete(id)`, `watchTicket(id) : Stream<Ticket>`, `myTickets(filter)`, `inbox(filter)`, `agentTasks()` | RG-04 à RG-18, RG-26 à RG-28 |
| `CategoryRepository` | domain | interface | `getAll()`, `save(category)`, `setActive(id, active)` | F18 |
| `StaffRepository` | domain | interface | `listStaff()`, `createStaff(role, …)`, `setActive(userId, active)` | RG-02 |
| `AnalyticsRepository` | domain | interface | `dashboard(period, categoryId) : DashboardStats`, `tickets(filter)`, `exportCsv(filter) : File` | F23, F25 |
| `NotificationRepository` | domain | interface | `watchMine() : Stream<List<AppNotification>>`, `markRead(id)`, `markAllRead()`, `registerDevice(token)` | F26 |
| `CreateTicket`, `CheckDuplicates`, `SupportTicket`, `ValidateTicket`, `RejectTicket`, `AssignTicket`, `StartTicket`, `ResolveTicket`, `ConfirmResolution`, `ReopenTicket`, `CloseByReporter`, `DeleteTicket` | domain | cas d'utilisation | `call(params) : Future<Result<T>>` | Une action métier chacune |
| `TicketRepositoryImpl` (et les autres `*Impl`) | data | implémentation | Implémente l'interface ; appelle `TicketRemoteDataSource` (Supabase) et `LocalCacheDataSource` (SQLite) ; convertit `TicketModel` ↔ `Ticket` | — |
| `ReportFormController`, `TicketDetailController`, `InboxController`, `AgentTasksController`, `DashboardController` | presentation | contrôleurs Riverpod | `AsyncNotifier` exposant l'état de l'écran et appelant les cas d'utilisation | — |

## 15. Diagrammes de séquence

Trois séquences décrivent les parcours qui traversent toutes les couches : la création d'un signalement, son traitement par l'administrateur avec la notification push, et sa résolution par l'agent. Flèche pleine = appel ; flèche pointillée = réponse.

### 15.1 Créer un signalement

&#91;embedded content: Séquence · créer un signalement avec détection de doublons\]

La vérification des doublons a lieu avant tout envoi de photo : si le citoyen choisit « Moi aussi », rien n'est stocké inutilement. Sinon, les photos sont envoyées dans Storage puis `create_ticket` enregistre le ticket, ses photos, l'historique et les notifications dans une seule transaction.

### 15.2 Valider un ticket et notifier le citoyen

&#91;embedded content: Séquence · valider un ticket et envoyer la notification push\]

L'application n'envoie jamais de notification elle-même : `change_ticket_status` écrit le statut, l'historique et les lignes de `notifications` ; le webhook déclenche ensuite `send-push`, qui passe par FCM. L'administrateur voit le résultat sans attendre l'envoi du push.

### 15.3 Résoudre puis confirmer

&#91;embedded content: Séquence · résolution par l'agent puis confirmation par le citoyen\]

La photo « après » est envoyée avant l'appel à `change_ticket_status`, qui refuse la transition sans elle (RG-07). L'application de l'agent et celle du citoyen se mettent à jour par Supabase Realtime ; le citoyen reçoit en plus une notification push.

## 16. Diagramme d'activité

Un signalement traverse quatre couloirs (citoyen, application, administrateur, agent) et cinq décisions avant d'aboutir à l'une des trois fins : soutien d'un ticket existant, rejet, ou clôture après réparation.

&#91;embedded content: Diagramme d'activité · parcours complet d'un signalement, 4 couloirs\]

Les décisions « GPS ? » et « Doublon ? » sont prises par l'application ; « Recevable ? » par l'administrateur ; « Même problème ? » et « Réparé ? » par le citoyen. Un refus de la réparation renvoie le ticket au même agent (une seule fois, sous 7 jours).

## 17. Base de données Supabase

La base compte 11 tables métier dans le schéma `public` de Supabase PostgreSQL, liées aux comptes de `auth.users`. Les écritures sensibles passent uniquement par des fonctions SQL (RPC) qui vérifient le rôle et les règles de gestion ; l'application n'insère ni ne modifie jamais directement un ticket. Tout le SQL est versionné dans `supabase/migrations/`.

### 17.1 Modèle de données

| Table | Rôle | Relations principales |
| --- | --- | --- |
| `profiles` | Profil et rôle de chaque utilisateur | 1–1 avec `auth.users` ; N–1 avec `districts` |
| `districts` | Quartiers d'Oujda (liste fixe) | 1–N avec `profiles`, `tickets` |
| `categories` | Catégories et sous-catégories (`parent_id`) | 1–N avec `tickets` (catégorie et sous-catégorie) |
| `tickets` | Signalements | N–1 auteur, N–1 agent assigné, N–1 catégorie |
| `ticket_photos` | Photos avant / après | N–1 avec `tickets` |
| `ticket_events` | Historique de chaque ticket | N–1 avec `tickets`, N–1 acteur |
| `ticket_supports` | « Moi aussi » (table d'association) | N–N entre `tickets` et `profiles` |
| `ratings` | Note de satisfaction | 1–1 avec `tickets` |
| `comments` | Commentaires (Could) | N–1 avec `tickets` |
| `notifications` | Notifications enregistrées | N–1 avec `profiles`, `tickets` |
| `device_tokens` | Jetons FCM des téléphones | N–1 avec `profiles` |

&#91;embedded content: Modèle physique de données · 10 tables représentées sur 11\]

`tickets` est la table centrale : auteur et agent pointent vers `profiles`, catégorie et sous-catégorie vers `categories`, et photos, historique, soutiens et note en dépendent. `ticket_supports` porte la relation plusieurs-à-plusieurs « Moi aussi » entre citoyens et tickets.

### 17.2 Schéma SQL

```sql
-- Extensions
create extension if not exists postgis;
create extension if not exists pg_cron;

-- Énumérations
create type user_role       as enum ('citoyen','agent','admin','analyste');
create type ticket_status   as enum ('soumis','valide','assigne','en_cours','resolu','cloture','rejete');
create type ticket_priority as enum ('basse','moyenne','haute','critique');
create type urgency_level   as enum ('faible','normale','urgente');
create type photo_kind      as enum ('avant','apres');
create type reject_reason   as enum ('doublon','hors_competence','infos_insuffisantes','abusif');
create type close_reason    as enum ('confirme','auto','erreur');

create table districts (
  id   smallserial primary key,
  name text not null unique
);

create table profiles (
  id                    uuid primary key references auth.users(id) on delete cascade,
  full_name             text not null check (char_length(full_name) between 2 and 60),
  email                 text not null,
  phone                 text,
  district_id           smallint references districts(id),
  avatar_url            text,
  role                  user_role not null default 'citoyen',
  allow_calls           boolean not null default false,
  notifications_enabled boolean not null default true,
  is_active             boolean not null default true,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  constraint allow_calls_needs_phone check (not allow_calls or phone is not null)
);

create table categories (
  id               smallserial primary key,
  parent_id        smallint references categories(id),   -- non nul = sous-catégorie
  name_fr          text not null,
  name_ar          text,
  icon             text not null,
  color            text not null,
  default_priority ticket_priority not null default 'moyenne',
  sla_hours        int not null check (sla_hours > 0),
  is_active        boolean not null default true,
  sort_order       smallint not null default 0
);

create sequence ticket_code_seq;

create table tickets (
  id                uuid primary key,                      -- généré par l'application
  code              text not null unique,                  -- CC-AAAA-NNNNNN (déclencheur)
  reporter_id       uuid references profiles(id) on delete set null,
  category_id       smallint not null references categories(id),
  subcategory_id    smallint references categories(id),
  description       text check (char_length(description) <= 500),
  location          geography(Point, 4326),                -- nul si géocodage impossible
  address           text,
  location_detail   text check (char_length(location_detail) <= 150),
  district_id       smallint references districts(id),
  urgency           urgency_level not null default 'normale',
  priority          ticket_priority,                       -- fixée à la validation
  status            ticket_status not null default 'soumis',
  is_anonymous      boolean not null default false,
  assigned_agent_id uuid references profiles(id),
  supporters_count  int not null default 0,
  reopen_count      smallint not null default 0 check (reopen_count <= 1),
  reject_reason     reject_reason,
  close_reason      close_reason,
  due_at            timestamptz not null,                  -- created_at + sla_hours
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  validated_at      timestamptz,
  assigned_at       timestamptz,
  resolved_at       timestamptz,
  closed_at         timestamptz
);
create index tickets_location_gix on tickets using gist (location);
create index tickets_status_idx   on tickets (status);
create index tickets_category_idx on tickets (category_id);
create index tickets_agent_idx    on tickets (assigned_agent_id);
create index tickets_reporter_idx on tickets (reporter_id);

create table ticket_photos (
  id           uuid primary key default gen_random_uuid(),
  ticket_id    uuid not null references tickets(id) on delete cascade,
  storage_path text not null,
  kind         photo_kind not null,
  uploaded_by  uuid references profiles(id) on delete set null,
  created_at   timestamptz not null default now()
);

create table ticket_events (
  id          bigserial primary key,
  ticket_id   uuid not null references tickets(id) on delete cascade,
  actor_id    uuid references profiles(id) on delete set null,
  actor_role  user_role,
  type        text not null check (type in ('creation','statut','modification','note','reassignation')),
  from_status ticket_status,
  to_status   ticket_status,
  note        text,
  created_at  timestamptz not null default now()
);

create table ticket_supports (
  ticket_id  uuid references tickets(id) on delete cascade,
  user_id    uuid references profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (ticket_id, user_id)
);

create table ratings (
  ticket_id  uuid primary key references tickets(id) on delete cascade,
  user_id    uuid references profiles(id) on delete set null,
  stars      smallint not null check (stars between 1 and 5),
  comment    text check (char_length(comment) <= 300),
  created_at timestamptz not null default now()
);

create table comments (
  id         bigserial primary key,
  ticket_id  uuid not null references tickets(id) on delete cascade,
  author_id  uuid references profiles(id) on delete set null,
  body       text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);

create table notifications (
  id         bigserial primary key,
  user_id    uuid not null references profiles(id) on delete cascade,
  ticket_id  uuid references tickets(id) on delete cascade,
  type       text not null,
  title      text not null,
  body       text not null,
  read_at    timestamptz,
  created_at timestamptz not null default now()
);

create table device_tokens (
  token      text primary key,
  user_id    uuid not null references profiles(id) on delete cascade,
  updated_at timestamptz not null default now()
);
```

### 17.3 Fonctions SQL (RPC) et déclencheurs

Toutes les fonctions sont `security definer`, vérifient `auth.uid()` et le rôle via `current_user_role()`, et lèvent une erreur explicite si une règle n'est pas respectée.

| Fonction / déclencheur | Appelée par | Ce qu'elle fait | Règles |
| --- | --- | --- | --- |
| `current_user_role()` | Politiques RLS, fonctions | Renvoie le rôle de l'utilisateur connecté (refuse si compte inactif) | RG-02 |
| `handle_new_user()` (déclencheur sur `auth.users`) | Supabase Auth | Crée la ligne `profiles` avec le rôle citoyen, le nom et l'avatar (Google) | RG-01 |
| `set_ticket_code()` (déclencheur avant insertion) | Insertion d'un ticket | Génère le code `CC-AAAA-NNNNNN` | RG-06 |
| `create_ticket(p_id, p_category_id, p_lat, p_lng, p_address, p_location_detail, p_district_id, p_description, p_urgency, p_is_anonymous, p_photo_paths)` | Citoyen | Insère ticket + photos + événement « creation », calcule `due_at`, notifie les administrateurs, renvoie le ticket | RG-04 à RG-07, RG-24 |
| `find_nearby_duplicates(p_category_id, p_lat, p_lng, p_radius_m default 50)` | Citoyen | Tickets ouverts de même catégorie dans le rayon, hors tickets de l'appelant, triés par distance, avec première photo | RG-26 |
| `support_ticket(p_ticket_id)` / `unsupport_ticket(p_ticket_id)` | Citoyen | Ajoute ou retire un soutien ; un déclencheur met à jour `supporters_count` | RG-27, RG-28 |
| `change_ticket_status(p_ticket_id, p_to, p_note, p_reject_reason, p_subcategory_id, p_priority, p_agent_id, p_after_photo_path)` | Citoyen, agent, administrateur | Applique la matrice de transitions (section 8) selon le rôle, remplit les dates (`validated_at`…), écrit l'événement, crée les notifications | RG-11 à RG-18 |
| `update_ticket_by_reporter(p_ticket_id, …)` | Citoyen | Modifie les champs autorisés selon le statut, journalise | RG-15 |
| `delete_ticket(p_ticket_id)` | Citoyen | Supprime le ticket (Soumis ou Validé) et ses photos | RG-16 |
| `rate_ticket(p_ticket_id, p_stars, p_comment)` | Citoyen | Enregistre la note | RG-21 |
| `get_reporter_contact(p_ticket_id)` | Agent, administrateur | Renvoie le téléphone seulement si RG-09 est respectée | RG-08, RG-09 |
| `public_map_tickets(p_category_id)` | Tous | Tickets Validé / Assigné / En cours, sans aucune colonne d'identité | F14 |
| `suggest_priority(p_ticket_id)` | Administrateur | Priorité suggérée (même calcul que la couche domain) | RG-23 |
| `dashboard_stats(p_from, p_to, p_category_id)` | Analyste, administrateur | Renvoie en JSON tous les indicateurs et séries de 6.7 | F23 |
| `analytics_tickets(p_from, p_to, filtres…)` | Analyste, administrateur | Liste des tickets sans identité, utilisée aussi pour l'export CSV | F25 |
| `auto_close_resolved()` | pg\_cron, toutes les heures | Passe à Clôturé (`close_reason = 'auto'`) les tickets Résolu depuis plus de 7 jours | RG-19 |
| `on_notification_insert` (Database Webhook) | Insertion dans `notifications` | Appelle l'Edge Function `send-push` | F26 |

### 17.4 Edge Functions

| Fonction | Appelée par | Pourquoi côté serveur |
| --- | --- | --- |
| `admin-create-user` | Administrateur (E21) | Créer un compte avec un rôle exige la clé service role, qui ne doit jamais être dans l'APK. La fonction vérifie d'abord que l'appelant est administrateur. |
| `delete-account` | Citoyen (E05) | Anonymise les tickets puis supprime le compte Auth (clé service role). |
| `send-push` | Webhook sur `notifications` | Lit les jetons de l'utilisateur dans `device_tokens` et envoie le message à FCM (API HTTP v1, compte de service stocké dans les secrets Supabase). Supprime les jetons invalides. |

### 17.5 Politiques de sécurité (RLS)

RLS est activé sur toutes les tables. Les colonnes `role` et `is_active` de `profiles` ne sont pas modifiables par les utilisateurs (`revoke update (role, is_active) on profiles from authenticated`).

| Table | Lecture (select) | Insertion | Modification | Suppression |
| --- | --- | --- | --- | --- |
| `profiles` | Soi-même ; administrateur : tous | Déclencheur uniquement | Soi-même (hors rôle et activation) ; administrateur via fonction | Edge Function uniquement |
| `districts`, `categories` | Tout utilisateur connecté | Administrateur (`categories`) | Administrateur (`categories`) | Interdite |
| `tickets` | Auteur ; soutiens ; agent assigné ; administrateur. Analyste et carte publique : uniquement via fonctions sans identité | Via `create_ticket` | Via `change_ticket_status` et `update_ticket_by_reporter` | Via `delete_ticket` |
| `ticket_photos` | Ceux qui voient le ticket | Via fonctions | Interdite | Cascade |
| `ticket_events` | Ceux qui voient le ticket | Via fonctions | Interdite | Cascade |
| `ticket_supports` | Soi-même | Via `support_ticket` | Interdite | Via `unsupport_ticket` |
| `ratings` | Auteur, administrateur, analyste | Via `rate_ticket` | Interdite | Interdite |
| `comments` | Ceux qui voient le ticket | Auteur, agent assigné, administrateur | Interdite | Administrateur |
| `notifications` | Destinataire | Fonctions uniquement | Destinataire (`read_at`) | Destinataire |
| `device_tokens` | Soi-même | Soi-même | Soi-même | Soi-même |

Exemple de politique :

```sql
alter table tickets enable row level security;

create policy "tickets_select" on tickets for select to authenticated using (
  reporter_id = auth.uid()
  or assigned_agent_id = auth.uid()
  or current_user_role() = 'admin'
  or exists (select 1 from ticket_supports s
             where s.ticket_id = tickets.id and s.user_id = auth.uid())
);
```

### 17.6 Stockage des fichiers

| Bucket | Accès | Chemin | Règle |
| --- | --- | --- | --- |
| `ticket-photos` | Privé, lecture par URL signée (1 h) | `{uid de l'auteur de l'envoi}/{ticket_id}/avant_1.jpg`, `…/apres.jpg` | Envoi autorisé seulement dans son propre dossier ; lecture si l'utilisateur peut voir le ticket |
| `avatars` | Lecture publique | `{uid}/avatar.jpg` | Écriture dans son propre dossier |

### 17.7 Persistance locale SQLite (F28)

Le cache local n'est pas un mode hors ligne (exclu par décision d'équipe) : il affiche instantanément les catégories et les derniers tickets consultés pendant le chargement réseau, puis les remplace par les données fraîches. Il illustre l'objectif pédagogique O5 (persistance locale SQLite) pour un coût faible ; l'équipe peut le retirer si le planning l'exige.

```sql
CREATE TABLE categories_cache (
  id INTEGER PRIMARY KEY, parent_id INTEGER, name_fr TEXT NOT NULL,
  icon TEXT, color TEXT, sla_hours INTEGER, is_active INTEGER, cached_at TEXT
);
CREATE TABLE tickets_cache (
  id TEXT PRIMARY KEY, code TEXT, category_id INTEGER, status TEXT, priority TEXT,
  address TEXT, thumbnail_path TEXT, supporters_count INTEGER,
  created_at TEXT, payload_json TEXT, cached_at TEXT
);
```

### 17.8 Données initiales (seed)

`supabase/seed.sql` crée : les 7 catégories et leurs sous-catégories (7.3), la liste des quartiers d'Oujda (Médina, Lazaret, Sidi Yahya, Hay Al Qods, Sidi Maafa…, liste complète à établir), les comptes de démonstration (1 administrateur, 2 agents, 1 analyste, 3 citoyens) et 40 tickets répartis dans Oujda, sur tous les statuts et toutes les catégories, avec historique et photos, pour que le tableau de bord et la carte soient parlants le jour de la démonstration.

## 18. Notifications

Chaque événement ci-dessous crée une ligne dans `notifications` (visible dans le centre de notifications) et une notification push. Les notifications ne sont jamais envoyées depuis l'application : elles sont créées par les fonctions SQL, donc impossibles à falsifier.

### 18.1 Événements et destinataires

| Événement | Destinataires | Titre | Message (exemple) |
| --- | --- | --- | --- |
| Nouveau ticket | Administrateurs | Nouveau signalement | CC-2026-000184 · Éclairage public · Hay Al Qods |
| « Moi aussi » ajouté | Auteur | Un autre citoyen est concerné | 3 personnes signalent ce problème |
| Validé | Auteur, soutiens | Signalement validé | Votre signalement CC-2026-000184 a été validé |
| Rejeté | Auteur | Signalement rejeté | Motif : Hors compétence de la commune |
| Assigné | Auteur, soutiens | Un technicien est désigné | Votre signalement sera traité sous 72 h |
| Assigné | Agent | Nouvelle tâche | CC-2026-000184 · Priorité haute · Bd Mohammed V |
| Réassigné | Ancien agent | Tâche retirée | CC-2026-000184 a été confié à un autre agent |
| En cours | Auteur, soutiens | Intervention en cours | Un technicien travaille sur votre signalement |
| Résolu | Auteur, soutiens | Problème résolu | Confirmez-vous la réparation ? |
| Rouvert | Agent, administrateurs | Ticket rouvert | Le citoyen indique que le problème persiste |
| Clôturé par erreur | Agent assigné (s'il existe) | Ticket annulé | Le citoyen a clôturé CC-2026-000184 (signalé par erreur) |
| Clôture automatique | Auteur | Ticket clôturé | Sans réponse de votre part, le ticket a été clôturé |

### 18.2 Fonctionnement technique

1. À la connexion, l'application demande la permission de notification (Android 13 et plus), récupère le jeton FCM et l'enregistre dans `device_tokens` ; elle le met à jour à chaque renouvellement et le supprime à la déconnexion.
2. Une fonction SQL (ex. `change_ticket_status`) insère les lignes dans `notifications`.
3. Le Database Webhook appelle l'Edge Function `send-push`, qui ignore les utilisateurs ayant désactivé les notifications puis envoie le message à FCM avec les données `{ticket_id, type}`.
4. Application fermée ou en arrière-plan : Android affiche la notification. Application ouverte : `flutter_local_notifications` l'affiche.
5. Un appui ouvre la route `/tickets/:id` adaptée au rôle (E12, E16 ou E23).

## 19. Sécurité et confidentialité

CityCare collecte peu de données personnelles et protège chaque donnée par une règle serveur. Le rapport final cite la loi marocaine 09-08 relative à la protection des données personnelles (autorité de contrôle : CNDP) ; une mise en service réelle exigerait une déclaration auprès de la CNDP, hors du cadre de ce projet académique.

### 19.1 Données personnelles

| Donnée | Obligatoire | Qui peut la voir | Finalité |
| --- | --- | --- | --- |
| Nom, email | Oui | L'utilisateur, l'administrateur | Identification, modération |
| Téléphone | Non | L'utilisateur, l'administrateur ; l'agent assigné seulement si l'appel est autorisé (RG-09) | Préciser le lieu par téléphone |
| Quartier, avatar | Non | L'utilisateur, l'administrateur | Statistiques par quartier, affichage |
| Position du signalement | Oui | Selon le ticket (matrice 4.2) ; sur la carte publique sans identité | Localiser l'incident |
| Photos | Oui | Ceux qui voient le ticket | Comprendre et prouver l'incident |

La position de l'utilisateur n'est lue qu'au moment du signalement (et pour la carte, si l'utilisateur l'autorise) ; elle n'est jamais enregistrée en dehors du ticket.

### 19.2 Mesures de sécurité

| Risque | Mesure |
| --- | --- |
| Un utilisateur lit ou modifie des données d'un autre | RLS sur toutes les tables ; écritures par fonctions SQL qui vérifient le rôle (17.3, 17.5) |
| Un citoyen se donne le rôle administrateur | Colonnes `role` et `is_active` non modifiables par les utilisateurs ; rôles attribués par Edge Function |
| Fuite de la clé service role | Clé uniquement dans les secrets des Edge Functions ; l'application ne contient que la clé publique `anon` |
| Accès direct aux photos | Bucket privé, URL signées valables 1 h |
| Photos montrant des visages ou des plaques | Message sur l'écran photo : « Évitez de photographier des personnes ou des plaques d'immatriculation » ; photos visibles uniquement par les personnes autorisées |
| Signalements abusifs | Comptes obligatoires, carte publique limitée aux tickets validés, rejet « Contenu abusif ou faux », identité visible par l'administrateur |
| Clés dans GitHub | `env.json` dans `.gitignore`, modèle `env.example.json` sans valeurs ; dépôt privé |
| Compte du personnel compromis | Désactivation immédiate par l'administrateur (`is_active = false` refusé par `current_user_role()`) |

## 20. Stratégie de tests

Les tests portent en priorité sur les règles métier (couche domain), qui sont les plus faciles à tester et les plus graves en cas d'erreur, puis sur les écrans critiques, puis sur une recette manuelle complète sur les deux téléphones Android de l'équipe (Hajar et Moussaoui). Objectif : 80 % de couverture sur `lib/features/*/domain`.

### 20.1 Niveaux de tests

| Niveau | Outil | Ce qui est testé | Exemples | Responsable |
| --- | --- | --- | --- | --- |
| Unitaire (domain) | `flutter_test` | Règles en Dart pur | `TicketStatusPolicy` : chaque transition × chaque rôle (RG-11, RG-14 à RG-18) ; `PrioritySuggester` (RG-23) ; `DueDateCalculator` et retard (RG-24) ; validateurs téléphone, mot de passe, description | Chaque développeur pour son module |
| Unitaire (data) | `flutter_test` + `mocktail` | Dépôts avec source de données simulée | Conversion JSON ↔ entité ; erreur Supabase traduite en `Failure` | Moussaoui |
| Widgets | `flutter_test` | Écrans et composants clés | E08 : « Envoyer » inactif sans photo ; 4e photo refusée ; `StatusBadge` affiche la bonne couleur ; E17 : sous-catégorie obligatoire | Riham, Hajar |
| Base de données | Éditeur SQL Supabase | Politiques RLS et fonctions | Script `supabase/tests/rls.sql` : un citoyen ne lit pas le ticket d'un autre ; un citoyen ne peut pas appeler une transition d'administrateur ; `find_nearby_duplicates` à 49 m et 51 m | Moussaoui |
| Recette manuelle | Téléphones Android réels | Parcours complets | Scénarios 20.2 | Hajar, Moussaoui |

### 20.2 Scénarios de recette

| ID | Scénario | Résultat attendu | Stories |
| --- | --- | --- | --- |
| R01 | Inscription email, déconnexion, connexion Google | Accueil citoyen ; profil créé avec nom Google | US-01, US-02 |
| R02 | Signalement complet avec 3 photos et GPS | Confirmation avec code ; ticket visible dans Mes signalements | US-05, US-06, US-09 |
| R03 | Signalement avec localisation refusée | Saisie manuelle de l'adresse ; ticket créé | US-06 |
| R04 | Second compte signale le même problème à 30 m | Feuille « Déjà signalé ? » ; compteur passé à 2 après « Moi aussi » | US-08 |
| R05 | L'administrateur valide puis assigne | L'auteur et le soutien reçoivent 2 notifications ; l'agent 1 | US-15, US-17, US-19 |
| R06 | L'agent commence puis résout sans photo, puis avec photo | Refus sans photo ; Résolu avec photo, citoyen notifié | US-24 |
| R07 | Le citoyen confirme et note 4 étoiles | Clôturé ; note visible dans le tableau de bord | US-13 |
| R08 | Le citoyen rouvre un ticket résolu, puis tente de rouvrir une 2e fois | Retour à Assigné ; 2e réouverture impossible | US-13 |
| R09 | L'administrateur rejette avec motif | Le citoyen voit Rejeté et le motif | US-18 |
| R10 | Le citoyen supprime un ticket Soumis, puis essaie sur un ticket Assigné | Suppression puis bouton absent | US-12 |
| R11 | Un ticket Résolu dont la date est reculée de 8 jours | Clôturé automatiquement dans l'heure | US-27 |
| R12 | Un citoyen appelle `change_ticket_status` vers Validé (requête forgée) | Erreur serveur, ticket inchangé | RG-11 |
| R13 | L'analyste change la période puis exporte en CSV | Indicateurs mis à jour ; fichier lisible dans Excel | US-25, US-26 |
| R14 | L'administrateur désactive un agent connecté | L'agent est déconnecté à sa prochaine action | US-21 |

Chaque anomalie trouvée en recette devient une issue GitHub étiquetée `bug` avec le numéro du scénario, le téléphone utilisé et une capture d'écran.

## 21. Organisation de l'équipe et répartition des tâches

Chaque membre possède un domaine : il le développe, en répond pendant la soutenance et rédige le chapitre correspondant du rapport. Les dates ci-dessous sont des dates de fin ; une tâche terminée est cochée ici et fermée sur GitHub.

### 21.1 Rôles

| Membre | Domaine | Responsabilités | Écrans |
| --- | --- | --- | --- |
| Yassine | Chef de projet, conception, design | Cahier des charges, maquettes et prototype Figma, design system et composants communs, squelette de l'application et navigation, revue des pull requests, rapport, vidéo, présentation, dépôt final | Thème, composants, routeur |
| Riham | Application citoyen | Authentification (écrans), signalement, doublons, suivi, carte publique, notifications côté interface | E01–E14 |
| Hajar | Backend Supabase et couche data | Schéma, RLS, fonctions SQL, Edge Functions, stockage, notifications push, cache SQLite, données de démonstration ; tests sur téléphone Android | — |
| Moussaoui | Administration, agent, analyse, qualité | Couche domain partagée et ses tests, modules administrateur, agent et analyste, recette, APK ; tests sur téléphone Android | E15–E27 |

### 21.2 Tâches de Yassine

- [ ] Faire valider ce cahier des charges par l'équipe et le publier dans `docs/` — 11/12
- [ ] Créer le dépôt GitHub `citycare`, protéger `main`, inviter l'équipe et le professeur — 11/12
- [ ] Créer le projet Flutter : arborescence 13.3, paquets 13.4, lints, `go_router` avec redirection par rôle — 12/12
- [ ] Design system Figma (couleurs, typographie, composants) — 12/12
- [ ] Maquettes Figma E01–E14 — 13/12 ; E15–E27 — 15/12
- [ ] Coder le thème et les composants communs de 12.5 — 14/12
- [ ] Prototype Figma cliquable (signalement, traitement administrateur, résolution agent) — 17/12
- [ ] Relire et fusionner les pull requests chaque soir — continu
- [ ] Rapport : introduction, conception, conclusion, assemblage final — 28/12
- [ ] Script, tournage et montage de la vidéo de démonstration — 30/12
- [ ] Présentation pour la soutenance — 30/12
- [ ] Dépôt final de tous les livrables — 31/12 à 18h00

### 21.3 Tâches de Riham

- [ ] E03 Connexion, E04 Inscription, E05 Profil (écrans et contrôleurs) — 15/12
- [ ] E08 Formulaire de signalement : catégorie, photos, localisation GPS et manuelle, champs — 16/12
- [ ] E09 Feuille des doublons et « Moi aussi », E10 Confirmation — 18/12
- [ ] E11 Mes signalements, E12 Détail avec historique en temps réel — 18/12
- [ ] E13 Modifier, actions Supprimer et Clôturer — 21/12
- [ ] E14 Confirmer, rouvrir, noter — 22/12
- [ ] E07 Accueil avec carte publique — 22/12
- [ ] E06 Centre de notifications, ouverture du ticket depuis une notification — 23/12
- [ ] E01 Démarrage, E02 Introduction et demandes de permissions — 23/12
- [ ] Tests de widgets du formulaire de signalement — 24/12
- [ ] Rapport : chapitre application citoyen — 27/12

### 21.4 Tâches de Moussaoui

- [ ] Projet Supabase, extensions PostGIS et pg\_cron, migration du schéma 17.2 — 12/12
- [ ] Déclencheurs (profil, code ticket, compteur) et seed des catégories et quartiers — 13/12
- [ ] Authentification email et Google (configuration Supabase et Google Cloud) — 14/12
- [ ] RLS de toutes les tables ; `create_ticket`, `find_nearby_duplicates`, `change_ticket_status` — 15/12
- [ ] Buckets de stockage et leurs politiques — 15/12
- [ ] Couche data Flutter : sources, modèles, dépôts (auth, tickets, catégories) — 17/12
- [ ] Fonctions restantes de 17.3 (modification, suppression, soutien, note, contact, carte, priorité) — 19/12
- [ ] Edge Functions `admin-create-user` et `delete-account` — 20/12
- [ ] Notifications : projet Firebase, `send-push`, webhook, enregistrement des jetons dans l'application — 22/12
- [ ] `dashboard_stats`, `analytics_tickets`, tâche pg\_cron de clôture automatique — 23/12
- [ ] Cache SQLite (F28) — 24/12
- [ ] Script de tests RLS et seed de démonstration (40 tickets) — 26/12
- [ ] Recette sur téléphone avec Hajar — 25/12 au 28/12
- [ ] Rapport : chapitre architecture et base de données — 27/12

### 21.5 Tâches de Hajar

- [ ] Couche domain partagée : entités et énumérations de la section 14 — 13/12
- [ ] `TicketStatusPolicy`, `PrioritySuggester`, `DueDateCalculator` et leurs tests unitaires — 15/12
- [ ] E15 Boîte de réception, E16 Revue du ticket — 17/12
- [ ] E17 Valider, E18 Rejeter, E19 Assigner — 19/12
- [ ] E22 Mes tâches (liste et carte), E23 Détail, E24 Résolution avec photo — 21/12
- [ ] E21 Comptes du personnel, E20 Catégories — 22/12
- [ ] E25 Tableau de bord (`fl_chart`), E26 Liste et export CSV — 24/12
- [ ] Recette complète R01–R14 sur téléphone — 25/12 au 28/12
- [ ] APK release signé et testé sur les deux téléphones — 28/12
- [ ] Rapport : chapitre tests et qualité — 27/12

### 21.6 Règles de travail

| Sujet | Règle |
| --- | --- |
| Communication | Groupe WhatsApp. Chaque soir, un message court : fait / à faire / bloqué. Un blocage de plus de 24 h est signalé immédiatement. |
| Disponibilité | Yassine travaille de 9h à 17h : revues, fusions et réponses en soirée et le week-end. |
| Réunion | Un appel par semaine (30 min) pour faire le point sur le planning de la section 22. |
| Tâches | Une issue GitHub par user story (US-xx) et par tâche technique ; tableau GitHub Projects : À faire, En cours, En revue, Terminé. |
| Branches | `main` (protégée, versions livrées) ← `dev` (intégration) ← `feature/US-05-photos`, `fix/R06-photo-apres`. |
| Commits | Préfixes `feat:`, `fix:`, `test:`, `docs:`, `refactor:` ; chaque membre commite depuis son propre compte GitHub (preuve du travail individuel). |
| Pull requests | Vers `dev`, relue et approuvée par une autre personne, `flutter analyze` et `flutter test` sans erreur. |
| Définition de « terminé » | Fusionné dans `dev`, conforme à la maquette, critères d'acceptation vérifiés sur un téléphone réel, états chargement / vide / erreur gérés, aucun texte en dur hors fichiers ARB. |
| À compléter | Adresses email et identifiants GitHub des 4 membres, pour les invitations au dépôt, à Supabase et à Figma. |

## 22. Planning jusqu'au dépôt final

Le travail se déroule en trois temps : développement en parallèle jusqu'au gel des fonctionnalités le jeudi 24/12, recette et documents du 25 au 30/12, dépôt le jeudi 31/12 à 18h00, six heures avant la limite officielle.

&#91;embedded content: Planning · 10 au 31 décembre 2026\]

Les tâches détaillées de chaque barre, avec leurs dates, sont en section 21. La soutenance (appel vidéo enregistré) a lieu en janvier 2027, à une date que le professeur communiquera.

## 23. Livrables et critères de validation

Sept livrables sont déposés ensemble au plus tard le jeudi 31/12/2026 à 18h00, six heures avant la limite officielle du 01/01/2027 à 00h00. Le code et l'APK sont aussi poussés sur la branche `main` du dépôt GitHub.

| Livrable | Contenu | Critère de validation | Responsable | Date |
| --- | --- | --- | --- | --- |
| Cahier des charges | Ce document, exporté en PDF | Validé par les 4 membres ; cohérent avec l'application livrée | Yassine | 11/12 (v1), 29/12 (v finale) |
| Prototype Figma | Design system, 27 écrans, 3 parcours cliquables | Lien partagé en lecture ; chaque écran porte son identifiant E01…E27 | Yassine | 17/12 |
| Code source | Dépôt GitHub, README (installation, configuration de `env.json`, comptes de démo), migrations SQL, Edge Functions | `flutter analyze` sans erreur, `flutter test` au vert, installation possible en suivant le README | Toute l'équipe | 28/12 |
| APK | APK release signé | S'installe et passe les scénarios R01–R14 sur les deux téléphones | Hajar | 28/12 |
| Rapport | PDF en français : introduction, analyse, conception (UML), architecture, base de données, réalisation (captures), tests, bilan, perspectives | Relu par les 4 membres ; chaque membre a rédigé son chapitre | Yassine (assemblage) | 29/12 |
| Vidéo de démonstration | Parcours complet : signalement, doublon, validation, assignation, résolution, confirmation, tableau de bord | Enregistrée sur téléphone réel, son clair, sous-titres des étapes | Yassine | 30/12 |
| Présentation | Support de soutenance (appel vidéo enregistré) | Chaque membre présente son domaine ; répétée au moins une fois avec chronomètre | Yassine | 30/12 |

## 24. Risques et mesures

Le risque principal est le temps : 22 jours entre ce document et la limite de dépôt, période de fêtes comprise. La réponse est la priorisation MoSCoW de la section 3 : les fonctionnalités Could sont abandonnées sans discussion si le planning glisse, et rien de nouveau n'est ajouté après le gel du 24/12.

| Risque | Probabilité | Impact | Prévention | Plan B | Suivi |
| --- | --- | --- | --- | --- | --- |
| Retard global sur le planning | Élevée | Élevé | Tâches datées (21), point quotidien WhatsApp, gel des fonctionnalités le 24/12 | Abandon des Could puis des Should, dans cet ordre | Yassine |
| Jalons J3 à J5 déjà passés | Certaine | Moyen | Livrer un dossier complet et cohérent au dépôt final | Expliquer la démarche dans le rapport | Yassine |
| Configuration de la connexion Google (empreintes SHA-1 debug et release) | Moyenne | Moyen | Configurée dès le 14/12, empreinte release ajoutée avant l'APK final | Connexion email seule pour la démonstration | Moussaoui |
| Notifications push (FCM + Edge Function) plus longues que prévu | Moyenne | Moyen | Commencer par l'insertion en base et le centre de notifications, le push ensuite | Temps réel Supabase + notifications locales quand l'application est ouverte | Moussaoui |
| Calcul de distance PostGIS mal maîtrisé | Faible | Moyen | Tests à 49 m et 51 m dans le script SQL | Formule de haversine en SQL pur | Moussaoui |
| Projet Supabase gratuit mis en pause après une période d'inactivité | Moyenne | Élevé le jour J | Utilisation régulière ; vérification la veille de la soutenance | Réactivation depuis le tableau de bord Supabase (quelques minutes) | Moussaoui |
| Membre indisponible (fêtes, examens, maladie) | Moyenne | Élevé | Code relu par un second membre, donc compris par deux personnes | Relais : Riham ↔ Hajar, Moussaoui ↔ Yassine | Yassine |
| Comportement différent selon les téléphones (permissions, caméra, GPS) | Moyenne | Moyen | Tests sur les deux téléphones dès la première fonctionnalité | Ajustements ciblés, émulateur en secours | Hajar |
| Démonstration en direct qui échoue (réseau, compte) | Moyenne | Élevé | Données de démo, comptes de test, partage de connexion | Vidéo de démonstration enregistrée | Yassine |
| Clé secrète publiée sur GitHub | Faible | Élevé | `env.json` ignoré, service role uniquement dans les secrets Supabase | Rotation immédiate des clés dans Supabase | Moussaoui |
| Pas de grille d'évaluation fournie | Certaine | Moyen | Couvrir explicitement les objectifs O1–O7 (section 2) et le montrer dans le rapport | — | Yassine |

## Annexe — Glossaire

| Terme | Définition |
| --- | --- |
| Ticket | Un signalement enregistré, avec un code unique (CC-AAAA-NNNNNN) et un statut |
| Soutien (« Moi aussi ») | Citoyen qui déclare être concerné par un ticket existant au lieu d'en créer un nouveau |
| Compteur | Nombre de citoyens concernés par un ticket : l'auteur + les soutiens |
| Délai cible | Temps maximal visé pour résoudre un ticket, défini par catégorie |
| Échéance | Date de création + délai cible ; au-delà, un ticket ouvert est « en retard » |
| MoSCoW | Priorisation Must / Should / Could / Won't |
| Couche domain | Partie du code en Dart pur qui contient les règles métier, indépendante de l'interface et de la base |
| Cas d'utilisation (use case) | Une action métier de la couche domain, ex. `CreateTicket`, `ChangeTicketStatus` |
| Dépôt (repository) | Interface qui cache l'origine des données (Supabase ou SQLite) |
| Riverpod | Bibliothèque de gestion d'état et d'injection de dépendances pour Flutter |
| Supabase | Plateforme qui fournit PostgreSQL, l'authentification, le stockage, le temps réel et des fonctions serveur |
| RLS (Row Level Security) | Règles PostgreSQL qui décident, ligne par ligne, qui peut lire ou modifier une donnée |
| RPC | Fonction SQL appelée depuis l'application (`supabase.rpc('create_ticket', …)`) |
| Edge Function | Fonction serveur TypeScript hébergée par Supabase, utilisée pour les opérations qui exigent la clé secrète |
| PostGIS | Extension PostgreSQL de calculs géographiques (distance de 50 m pour les doublons) |
| pg\_cron | Extension PostgreSQL qui exécute une tâche à intervalle régulier |
| FCM | Firebase Cloud Messaging, service gratuit qui livre les notifications push sur Android |
| Géocodage / géocodage inverse | Conversion d'une adresse en coordonnées GPS / de coordonnées en adresse |
| APK release | Fichier d'installation Android signé, livré au professeur |
| Gel des fonctionnalités | Date après laquelle on ne développe plus rien de nouveau, seulement des corrections (24/12/2026) |
