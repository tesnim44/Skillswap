# Rapport de correspondance - Cahier des charges / projet LinkUp

## Objet du rapport

Ce document indique, pour chaque partie du cahier des charges de **SkillSwap**, où elle est réalisée dans le projet, comment elle fonctionne et quels composants Flutter ou backend elle utilise.

> Note de nomenclature : le cahier utilise le nom **SkillSwap**, tandis que l'application et le dépôt emploient aussi **LinkUp**. Il est conseillé de choisir un seul nom avant la livraison.

## Architecture générale

```text
Application Flutter
  Ecrans (StatefulWidget / StatelessWidget)
       -> Provider (ChangeNotifier)
       -> Services Dart
       -> Dio / REST + Socket.IO
API Express / Node.js
       -> Controllers et services métier
       -> Mongoose
MongoDB
```

Le backend est la source de vérité : Flutter affiche et met à jour les données via l'API REST. Socket.IO ajoute la réception en temps réel des messages, mais les messages sont toujours enregistrés par l'API avant d'être diffusés.

Principaux points d'entrée :

- `frontend-flutter/lib/main.dart` : initialise le stockage sécurisé, le client API, Socket.IO et les providers globaux.
- `frontend-flutter/lib/core/routing/app_router.dart` : définit toutes les routes et protège les espaces étudiant/admin.
- `frontend-flutter/lib/core/network/api_client.dart` : ajoute automatiquement le jeton Bearer aux requêtes Dio.
- `backend/src/app.js` : monte les routes REST.
- `backend/server.js` : connexion MongoDB et démarrage de Socket.IO.

## 1. Informations générales

| Élément du cahier | Correspondance dans le projet |
|---|---|
| Titre : SkillSwap | Nom Flutter : `skillswap_mobile`; titre d'interface : `LinkUp` dans `frontend-flutter/lib/main.dart`. |
| Application mobile Flutter | Client mobile dans `frontend-flutter/`. |
| Backend commun | API Node.js/Express dans `backend/`, utilisée aussi par `frontend-react/`. |

## 2. Présentation du projet, problématique et objectifs

L'objectif est l'échange non financier de compétences entre étudiants. Cette idée est réalisée par :

- Les annonces de compétences proposées et recherchées : `backend/src/models/Skill.js`.
- La découverte/recherche : `frontend-flutter/lib/features/student/discovery/discovery_screen.dart`.
- La suggestion de profils complémentaires : `frontend-flutter/lib/features/student/matching/matching_screen.dart` et `backend/src/services/matching.service.js`.
- La proposition et le suivi d'un échange : `frontend-flutter/lib/features/student/exchanges/exchanges_screen.dart` et `backend/src/services/exchange.service.js`.
- La communication et la confiance : chat, signalements et modération.

## 3. Utilisateurs cibles et rôles

| Utilisateur du cahier | Où il est défini | Fonctionnement |
|---|---|---|
| Étudiant | `backend/src/models/User.js` (`role: student`) | Peut gérer son profil, ses compétences, rechercher, proposer un échange et discuter. |
| Administrateur | `backend/src/models/User.js` (`role: admin`) | Accède aux tableaux de bord, comptes, échanges et signalements. |
| Contrôle d'accès | `backend/src/middleware/auth.middleware.js` et `frontend-flutter/lib/core/routing/app_router.dart` | Le backend vérifie réellement le jeton, le rôle et la suspension. Le routeur Flutter redirige l'utilisateur vers son espace approprié. |

## 4. Fonctionnalités principales

### 4.1 Authentification et rôles

**Emplacements**

- Écrans : `features/auth/screens/login_screen.dart`, `features/auth/screens/signup_screen.dart`, `features/auth/screens/suspended_screen.dart`.
- État Flutter : `providers/auth_provider.dart`.
- Communication mobile : `services/auth_service.dart`, `core/network/api_client.dart`, `core/storage/token_storage.dart`.
- Backend : `routes/auth.routes.js`, `controllers/auth.controller.js`, `middleware/auth.middleware.js`.

**Processus**

1. L'étudiant remplit un formulaire dans `LoginScreen` ou `SignupScreen`.
2. Ces écrans sont des `StatefulWidget`, car ils conservent les contrôleurs de texte, les erreurs et l'état de chargement.
3. `AuthProvider`, un `ChangeNotifier`, appelle `AuthService`.
4. `AuthService` envoie la requête via Dio à `/api/auth/register` ou `/api/auth/login`.
5. Le backend valide les données, hache le mot de passe avec `bcryptjs`, puis signe un JWT.
6. Sur mobile, `TokenStorage` conserve ce JWT avec `flutter_secure_storage`.
7. `ApiClient` lit le jeton et ajoute `Authorization: Bearer <token>` à chaque requête protégée.
8. `GoRouter` redirige ensuite vers `/app` pour un étudiant ou `/admin` pour un administrateur.

### 4.2 Profil et compétences

**Emplacements**

- Profil : `features/student/profile/profile_screen.dart` et `services/user_service.dart`.
- Liste des compétences : `features/student/skills/my_skills_screen.dart`.
- Création/modification : `features/student/skills/skill_form_screen.dart`.
- État : `providers/my_skills_provider.dart`.
- Backend : `models/Skill.js`, `controllers/skill.controller.js`, `routes/skill.routes.js`.

**Processus**

1. L'étudiant modifie ses informations personnelles dans `ProfileScreen` ou ouvre le formulaire d'annonce.
2. `ProfileScreen`, `MySkillsScreen` et `SkillFormScreen` sont des `StatefulWidget`, car ils gèrent des champs, filtres, étapes et actions asynchrones.
3. `MySkillsProvider` conserve la liste des annonces, l'état de chargement et les erreurs ; il avertit les widgets avec `notifyListeners()`.
4. `SkillService` appelle les routes REST de création, lecture, modification et suppression.
5. MongoDB enregistre l'annonce : nom, titre, description, catégorie, niveau, type `offered`/`wanted`, disponibilité et propriétaire.
6. Le backend vérifie que seul le propriétaire peut modifier ou supprimer sa compétence.

### 4.3 Recherche et matching

**Emplacements**

- Recherche : `features/student/discovery/discovery_screen.dart`, `providers/discovery_provider.dart`, `services/skill_service.dart`.
- Matching : `features/student/matching/matching_screen.dart`, `providers/matching_provider.dart`, `services/matching_service.dart`.
- Cartes : `widgets/cards/skill_card.dart` et `widgets/cards/match_card.dart`.
- Algorithme : `backend/src/services/matching.service.js`.

**Processus**

1. L'utilisateur choisit une recherche ou des filtres dans `DiscoveryScreen`.
2. `DiscoveryProvider` appelle `SkillService` et remplace ou ajoute les résultats paginés.
3. Pour les suggestions, `MatchingProvider` appelle `/matching`.
4. Le backend récupère les compétences demandées et proposées de l'utilisateur courant.
5. Il cherche chez les autres étudiants les offres qui répondent aux demandes et les demandes qui répondent aux offres.
6. Une égalité exacte de compétence vaut plus qu'une égalité de catégorie. Les profils avec échange réciproque (`mutual`) sont classés avant les correspondances à sens unique.
7. `MatchCard` est un `StatelessWidget` : il reçoit une correspondance déjà calculée et l'affiche sans garder d'état local.

### 4.4 Échanges et historique

**Emplacements**

- Proposition : `widgets/common/propose_exchange_sheet.dart`.
- Liste : `features/student/exchanges/exchanges_screen.dart`.
- Carte/action : `widgets/cards/exchange_card.dart`.
- État : `providers/exchanges_provider.dart`.
- Backend : `models/Exchange.js`, `services/exchange.service.js`, `controllers/exchange.controller.js`.

**Processus**

1. L'utilisateur sélectionne une annonce et ouvre `ProposeExchangeSheet`.
2. Ce panneau est un `StatefulWidget` : il garde le choix de l'annonce offerte, le message et l'état d'envoi.
3. `ExchangeService` crée l'échange avec l'annonce cible et l'annonce proposée.
4. Le backend vérifie que la cible appartient à un autre étudiant, que l'offre appartient au demandeur, que les compétences sont compatibles et qu'un échange actif identique n'existe pas déjà.
5. L'échange est créé avec le statut `pending` et un instantané des deux annonces.
6. Le destinataire accepte ou refuse ; le demandeur peut annuler ; les deux participants peuvent terminer un échange accepté.
7. Les statuts possibles sont `pending`, `accepted`, `rejected`, `cancelled` et `completed`.

### 4.5 Conversations et messagerie

**Emplacements**

- Conversations : `features/student/messaging/conversations_screen.dart`.
- Chat : `features/student/messaging/chat_screen.dart`.
- État : `providers/conversations_provider.dart` et `providers/chat_provider.dart`.
- Temps réel : `services/realtime_service.dart`.
- Backend : `models/Conversation.js`, `models/Message.js`, `controllers/conversation.controller.js`, `controllers/message.controller.js`, `sockets/index.js`.

**Processus**

1. Une conversation est créée ou retrouvée pour deux étudiants ; `participantsKey` évite les doublons.
2. Le `ChatProvider` charge l'historique REST et envoie un nouveau message.
3. Le serveur vérifie que l'expéditeur participe bien à la conversation, enregistre le message MongoDB, met à jour le dernier message, puis émet `message:new` par Socket.IO.
4. `SocketRealtimeService` reçoit l'événement et l'ajoute aux flux Dart.
5. Les providers mettent à jour l'interface, les messages non lus et les accusés de lecture sans recharger tout l'écran.
6. Les écrans de conversations et de chat sont des `StatefulWidget` car ils gèrent cycle de vie, scroll, saisie et abonnements.

### 4.6 Administration et modération

**Emplacements**

- Tableau de bord : `features/admin/dashboard/admin_home_screen.dart`.
- Utilisateurs : `features/admin/users/screens/admin_users_screen.dart`.
- Signalements : `features/admin/reports/admin_reports_screen.dart`.
- Échanges : `features/admin/exchanges/admin_exchanges_screen.dart`.
- État : `providers/admin_dashboard_provider.dart`, `admin_users_provider.dart`, `admin_reports_provider.dart`, `admin_exchanges_provider.dart`.
- Backend : `routes/admin.routes.js`, `controllers/admin.controller.js`, `models/Report.js`.

**Processus**

1. Le routeur redirige un administrateur authentifié vers `/admin`.
2. Les `ChangeNotifier` chargent les statistiques, utilisateurs, signalements et échanges avec `AdminService`.
3. L'admin peut rechercher/filtrer les comptes, suspendre ou réactiver un étudiant et traiter un signalement.
4. Lors d'une suspension, le backend modifie le statut du compte et envoie aussi l'événement `account:suspended` via Socket.IO.
5. L'application supprime alors le jeton de l'étudiant et le redirige vers l'écran de suspension.

### 4.7 Avis et évaluations : écart à corriger

L'interface mobile est présente dans `widgets/common/review_sheet.dart` et le client dans `services/review_service.dart`. Toutefois, le client appelle `/reviews` alors que ce dépôt ne contient ni modèle `Review`, ni route, ni contrôleur backend correspondant.

**Conclusion :** les signalements sont fonctionnels de bout en bout, mais les notes/commentaires annoncés dans le cahier ne peuvent pas encore être enregistrés. Il faut ajouter le modèle MongoDB, les routes, le contrôleur, les validations et les règles d'autorisation pour terminer cette fonctionnalité.

## 5. Interfaces et écrans prévus

| Écran du cahier | Implémentation Flutter | Type principal |
|---|---|---|
| Accueil | `features/home/home_screen.dart` | `StatelessWidget` |
| Connexion et inscription | `features/auth/screens/login_screen.dart`, `signup_screen.dart` | `StatefulWidget` |
| Tableau de bord étudiant | `features/student/dashboard/student_home_screen.dart` | `StatelessWidget` + Provider |
| Profil | `features/student/profile/profile_screen.dart` | `StatefulWidget` |
| Gestion des compétences | `features/student/skills/my_skills_screen.dart`, `skill_form_screen.dart` | `StatefulWidget` |
| Recherche et suggestions | `features/student/discovery/discovery_screen.dart`, `matching_screen.dart` | `StatefulWidget` |
| Échanges | `features/student/exchanges/exchanges_screen.dart` | `StatefulWidget` |
| Conversations/chat | `features/student/messaging/conversations_screen.dart`, `chat_screen.dart` | `StatefulWidget` |
| Tableau de bord admin | `features/admin/dashboard/admin_home_screen.dart` | `StatelessWidget` + Provider |
| Gestion utilisateurs, signalements, échanges | `features/admin/users/`, `features/admin/reports/`, `features/admin/exchanges/` | Écrans Flutter + Provider |

## 6. Données gérées

| Donnée du cahier | Modèle backend | Informations principales |
|---|---|---|
| Utilisateurs | `backend/src/models/User.js` | identité, e-mail, mot de passe haché, photo, bio, université, ville, rôle, statut. |
| Compétences | `backend/src/models/Skill.js` | nom, catégorie, niveau, type, disponibilité, propriétaire. |
| Échanges | `backend/src/models/Exchange.js` | participants, annonces concernées, snapshots, message, statut et dates. |
| Conversations/messages | `backend/src/models/Conversation.js`, `Message.js` | participants, dernier message, contenu, expéditeur et lecture. |
| Signalements | `backend/src/models/Report.js` | auteur, utilisateur signalé, motif, description, résolution. |
| Avis | Aucun modèle backend présent | Fonctionnalité incomplète. |

## 7. Technologies et outils réellement utilisés

| Domaine | Technologies |
|---|---|
| Application mobile | Dart, Flutter, Material Design. |
| État et navigation | Provider / `ChangeNotifier`, GoRouter. |
| Réseau mobile | Dio, REST JSON, Socket.IO client. |
| Stockage du jeton | `flutter_secure_storage`. |
| API | Node.js, Express 5, Zod. |
| Données | MongoDB et Mongoose. |
| Sécurité | JWT, bcryptjs, Helmet, CORS, rate limiting, validation Zod. |

SQLite et Firebase étaient proposés comme possibilités dans le cahier, mais ne sont pas utilisés dans cette implémentation.

## 8. Organisation du travail

Le cahier attribue l'authentification/profil, le matching/compétences et les échanges/messagerie/admin à différents membres. Cette répartition n'est pas représentée techniquement par le code source : il faudrait consulter l'historique Git, les commits ou une documentation d'équipe pour l'attester.

## 9. Planning prévisionnel

Les étapes d'analyse, interfaces, fonctionnalités, tests et finalisation figurent dans le cahier, mais les dates ne sont pas stockées dans l'application. Elles ne peuvent donc pas être confirmées par une analyse du code.

## 10. Résultat attendu

Le résultat attendu est largement couvert : application Flutter interactive, authentification, profils, compétences, recherche, matching, échanges, chat temps réel, administration et signalements.

Le point restant pour une conformité complète est l'implémentation backend des avis et notations.

## Rappel : rôle des composants Flutter

- **`StatelessWidget`** : widget visuel sans état local modifiable, adapté aux cartes, écrans de présentation et affichages de données fournies par Provider.
- **`StatefulWidget`** : widget qui conserve un état temporaire, par exemple un formulaire, un contrôleur de texte, un onglet, une sélection, un chargement ou un abonnement Socket.
- **`ChangeNotifier`** : objet de gestion d'état ; après une réponse API, il appelle `notifyListeners()` pour reconstruire les widgets qui l'écoutent.
- **Provider** : rend un service ou un `ChangeNotifier` accessible dans l'arbre des widgets via `context.read`, `context.watch` ou `context.select`.
- **Service Dart** : couche sans interface qui prépare les appels API et transforme les réponses en modèles.
- **Modèle Dart/Mongoose** : structure les données côté mobile et côté MongoDB.
