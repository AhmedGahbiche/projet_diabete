# Système de Stockage Local Persistant - Application Diabète

## 📋 Vue d'ensemble

Le système de stockage local a été implémenté pour permettre à chaque utilisateur de:
- **S'enregistrer** avec création d'un compte unique
- **Se connecter** avec ses identifiants
- **Sauvegarder** ses données personnelles (nom, âge, email, téléphone, adresse, etc.)
- **Stocker** son historique de saisies quotidiennes de manière persistante
- **Rester connecté** après fermeture et réouverture de l'app
- **Se déconnecter** en supprimant la session

## 🏗️ Architecture

### 1. **Modèles de données**

#### `User` (lib/models/user.dart)
Représente un utilisateur avec ses informations personnelles:
```dart
- id: String (UUID unique)
- username: String
- email: String
- password: String
- dateOfBirth: String (YYYY-MM-DD)
- gender: String (M/F)
- name: String
- age: String
- phone: String
- address: String
- city: String
- postalCode: String
- createdAt: DateTime
```

#### `DailyEntry` (lib/models/daily_entry.dart)
Représente une saisie quotidienne (déjà existante)

### 2. **Services**

#### `UserService` (lib/services/user_service.dart)
Gère tous les aspects liés aux utilisateurs:
- **registerUser()** - Créer un nouveau compte
- **loginUser()** - Se connecter
- **loadCurrentUser()** - Charger l'utilisateur courant au démarrage
- **updateUserProfile()** - Mettre à jour le profil
- **logout()** - Se déconnecter
- **getCurrentUser()** - Obtenir l'utilisateur connecté
- **isLoggedIn()** - Vérifier si quelqu'un est connecté

**Stockage:** 
- `users.json` - Base de données locale de tous les utilisateurs
- `current_user.json` - Utilisateur actuellement connecté

#### `UserDailyEntryService` (lib/services/user_daily_entry_service.dart)
Gère le stockage persistant des saisies quotidiennes **par utilisateur**:
- **saveEntry()** - Sauvegarder une nouvelle saisie
- **getAllEntries()** - Récupérer toutes les saisies de l'utilisateur
- **updateEntry()** - Mettre à jour une saisie existante
- **deleteEntry()** - Supprimer une saisie
- **clearAllEntries()** - Supprimer toutes les saisies
- **getEntryById()** - Obtenir une saisie spécifique
- **getUserStatistics()** - Calculer les statistiques (moyennes, etc.)

**Stockage:**
- `entries/{userId}_entries.json` - Saisies persistentes pour chaque utilisateur

### 3. **Intégration dans les pages**

#### `LoginPage`
✅ Mise à jour:
- Intégration avec `UserService.loginUser()`
- Validation des identifiants
- Navigation vers `HomePage` après connexion réussie

#### `RegisterPage`
✅ Mise à jour:
- Intégration avec `UserService.registerUser()`
- Création automatique d'un nouvel utilisateur
- Navigation vers `HomePage` après enregistrement réussi

#### `HomePage`
✅ Mise à jour:
- Utilise `UserDailyEntryService.saveEntry()` pour persister les données
- Chaque saisie est associée à l'utilisateur actuellement connecté

#### `HistoryPage`
✅ Mise à jour:
- Charge les saisies avec `UserDailyEntryService.getAllEntries()`
- Affiche uniquement l'historique de l'utilisateur connecté

#### `EditProfilePage`
✅ Mise à jour:
- Intégration avec `UserService.updateUserProfile()`
- Chargement du profil utilisateur au démarrage
- Sauvegarde persistente des modifications

#### `ProfilePage`
✅ Mise à jour:
- Affiche le nom et l'âge de l'utilisateur connecté
- Bouton de déconnexion qui appelle `UserService.logout()`

#### `main.dart`
✅ Mise à jour:
- Charge l'utilisateur connecté au démarrage
- Affiche `HomePage` si connecté, sinon `LoginPage`
- Gestion automatique de la persistance de session

## 📦 Dépendances ajoutées

```yaml
path_provider: ^2.1.1  # Accès au système de fichiers
uuid: ^4.0.0          # Génération d'IDs uniques
```

## 🔄 Flux de données

### Enregistrement
```
1. User remplit formulaire dans RegisterPage
2. Clic sur "Sign up"
3. UserService.registerUser() crée un nouvel User
4. User est ajouté à users.json
5. User devient current_user
6. Navigation vers HomePage
```

### Connexion
```
1. User entre identifiants dans LoginPage
2. Clic sur "Sign in"
3. UserService.loginUser() vérifie les identifiants dans users.json
4. Si valides, User devient current_user
5. Navigation vers HomePage
```

### Persistence de session
```
1. Au démarrage (main.dart)
2. UserService.loadCurrentUser() charge current_user.json
3. Si utilisateur trouvé → HomePage
4. Si pas d'utilisateur → LoginPage
```

### Sauvegarde de saisie quotidienne
```
1. User remplit formulaire dans HomePage
2. Clic sur "Enregistrer"
3. UserDailyEntryService.saveEntry() crée une DailyEntry
4. Entry est sauvegardée dans {userId}_entries.json
5. Historique mis à jour automatiquement
```

### Mise à jour profil
```
1. User modifie champs dans EditProfilePage
2. Clic sur "Enregistrer"
3. UserService.updateUserProfile() met à jour l'User
4. Users.json et current_user.json sont synchronisés
5. ProfilePage affiche les nouvelles données
```

### Déconnexion
```
1. User clique "Se déconnecter" dans ProfilePage
2. UserService.logout() supprime current_user.json
3. Navigation vers LoginPage
4. Au prochain démarrage → LoginPage affichée
```

## 💾 Structure des fichiers de stockage

Les fichiers sont stockés dans `getApplicationDocumentsDirectory()`:

```
Documents/
├── users.json                    # Base de données de tous les utilisateurs
├── current_user.json             # Utilisateur connecté (optionnel)
└── entries/
    ├── {userId1}_entries.json    # Saisies de l'utilisateur 1
    ├── {userId2}_entries.json    # Saisies de l'utilisateur 2
    └── ...
```

## 🔐 Sécurité

⚠️ **Notes importantes:**
- Les mots de passe sont stockés en clair (à améliorer avec du hashing en production)
- Utiliser bcrypt ou Argon2 pour hasher les mots de passe
- Envisager une authentification serveur en production

## ✨ Fonctionnalités implémentées

✅ Multi-utilisateur (chaque utilisateur a ses propres données)
✅ Persistance locale (survit à la fermeture/réouverture)
✅ Identification unique (UUID pour chaque utilisateur)
✅ Historique intact et séparé par utilisateur
✅ Profil utilisateur sauvegardé
✅ Session persistante (reste connecté après fermeture)
✅ Déconnexion propre
✅ Statistiques utilisateur calculables

## 🚀 Utilisation

### Enregistrement
1. Lancer l'app → LoginPage
2. Cliquer "Register now"
3. Remplir le formulaire (username, email, password, date de naissance, genre)
4. Cliquer "Sign up"
5. Automatiquement connecté et direction HomePage

### Connexion
1. LoginPage
2. Entrer username et password
3. Cliquer "Sign in"
4. Direction HomePage

### Saisie quotidienne
1. HomePage → Remplir le formulaire
2. Cliquer "Enregistrer"
3. Données sauvegardées dans l'historique

### Consulter historique
1. Barre de navigation → Historique
2. Voir toutes les saisies de l'utilisateur connecté

### Modifier profil
1. ProfilePage → "Modifier Profil"
2. Éditer les informations
3. Cliquer "Enregistrer"
4. Modifications sauvegardées

### Déconnexion
1. ProfilePage → "Se déconnecter"
2. Retour à LoginPage
3. Au prochain lancement → LoginPage (session terminée)

## 🔄 Points d'intégration clés

| Classe | Méthode | Intégration |
|--------|---------|-------------|
| LoginPage | signUserIn() | UserService.loginUser() |
| RegisterPage | signUserUp() | UserService.registerUser() |
| HomePage | Bouton Enregistrer | UserDailyEntryService.saveEntry() |
| HistoryPage | initState | UserDailyEntryService.getAllEntries() |
| EditProfilePage | initState | ProfileData.loadFromUser() |
| EditProfilePage | Bouton Enregistrer | UserService.updateUserProfile() |
| ProfilePage | initState | ProfileData.loadFromUser() |
| ProfilePage | Bouton Déconnexion | UserService.logout() |
| main.dart | main() | UserService.loadCurrentUser() |

## 📊 Exemple de JSON sauvegardé

### users.json
```json
[
  {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "ahmed",
    "email": "ahmed@example.com",
    "password": "password123",
    "dateOfBirth": "1990-01-15",
    "gender": "M",
    "name": "Ahmed Gahbiche",
    "age": "34",
    "phone": "+33612345678",
    "address": "123 Rue de la Paix",
    "city": "Paris",
    "postalCode": "75000",
    "createdAt": "2024-12-16T10:30:00.000Z"
  }
]
```

### current_user.json
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "username": "ahmed",
  ...
}
```

### entries/{userId}_entries.json
```json
[
  {
    "id": "1702777800000",
    "date": "lundi 16 décembre 2024",
    "time": "10:30",
    "glycemieMatinale": "1.15",
    "glycemie2h": "1.65",
    "novoRapid": "6",
    "lantus": "24",
    "alimentation": "Petit-déjeuner: pain, beurre...",
    "activites": "Marche 30 minutes",
    "notes": "Bien au revoir"
  }
]
```

## 🐛 Débogage

Pour voir les logs de l'application:
```dart
// UserService affiche les erreurs
print('Erreur lors de la connexion: $e');

// Vérifier le répertoire de stockage
final dir = await getApplicationDocumentsDirectory();
print('Stockage: ${dir.path}');
```

## 🔮 Améliorations futures

- [ ] Hachage des mots de passe (bcrypt, Argon2)
- [ ] Authentification biométrique
- [ ] Synchronisation avec un serveur backend
- [ ] Chiffrement des données sensibles
- [ ] Sauvegarde/Restauration en cloud
- [ ] Contrôle d'accès basé sur les rôles
- [ ] Audit trail (journalisation des actions)
- [ ] Export des données utilisateur

## 📞 Support

Pour toute question ou problème, consultez les logs ou vérifiez la structure des fichiers JSON stockés localement.
