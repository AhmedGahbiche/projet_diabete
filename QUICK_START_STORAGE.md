# 🚀 QUICK START - Guide rapide de mise en route

## ⚡ En 5 minutes

### 1. Installer les dépendances
```bash
cd front
flutter pub get
```

### 2. Lancer l'app
```bash
flutter run
```

### 3. Première utilisation - Créer un compte
1. **LoginPage** s'affiche automatiquement
2. Cliquez **"Register now"**
3. Remplissez le formulaire:
   - Username: `ahmed`
   - Email: `ahmed@example.com`
   - Password: `password123`
   - Genre: Sélectionnez
   - Date de naissance: Sélectionnez
4. Cliquez **"Sign up"**
5. 🎉 Vous êtes connecté!

### 4. Entrer vos données
1. **HomePage** s'affiche
2. Remplissez le formulaire de saisie quotidienne:
   - Glycémie matinale
   - Glycémie 2h après repas
   - Doses d'insuline
   - Repas et activités
3. Cliquez **"Enregistrer"**
4. Vérifiez dans **Historique**

### 5. Modifier votre profil
1. Allez à **Profil** (barre de navigation)
2. Cliquez **"Modifier Profil"**
3. Mettez à jour vos informations:
   - Nom complet
   - Email
   - Téléphone
   - Adresse
4. Cliquez **"Enregistrer"**

### 6. Se déconnecter
1. **Profil** → **"Se déconnecter"**
2. De retour à **LoginPage**
3. Vous pouvez créer un autre compte ou vous reconnecter

## 📱 Fonctionnalités principales

| Fonctionnalité | Page | Statut |
|---|---|---|
| Enregistrement | RegisterPage | ✅ Persistant |
| Connexion | LoginPage | ✅ Persistant |
| Session | main.dart | ✅ Auto-restée |
| Saisies quotidiennes | HomePage | ✅ Par utilisateur |
| Historique | HistoryPage | ✅ Par utilisateur |
| Profil | ProfilePage | ✅ Modifiable |
| Déconnexion | ProfilePage | ✅ Nettoyée |

## 💾 Où sont les données stockées?

**Sur votre appareil** dans:
```
Documents/
├── users.json                  ← Tous les utilisateurs
├── current_user.json           ← Utilisateur connecté
└── entries/{userId}_entries.json ← Historique
```

Exemple (accès au répertoire sur mobile):
- **Android**: `/data/user/0/com.example.flutter_application_1/app_flutter/`
- **iOS**: `Library/Application Support/`

## 🧪 Tests rapides

### Test: Multi-utilisateur
```
1. Enregistrer "user1" avec données
2. Se déconnecter
3. Enregistrer "user2" avec d'autres données
4. Se déconnecter
5. Connexion avec "user1" → voir ses données
6. Déconnexion → Connexion avec "user2" → voir ses données
```

### Test: Persistance
```
1. Enregistrer un utilisateur et ajouter des saisies
2. Fermer complètement l'app
3. Relancer l'app
4. Utilisateur devrait toujours être connecté
5. Historique devrait être intact
```

### Test: Session
```
1. Connecter "user1"
2. Fermer l'app (Cmd+Q ou fermer la fenêtre)
3. Relancer l'app
4. "user1" devrait être automatiquement reconnecté
```

## 🔐 Identifiants de test

Après enregistrement, utilisez ces identifiants pour tester la reconnexion:
```
Username: ahmed
Password: password123
```

## 📊 Exemple de données JSON

Les données sont stockées en JSON lisible:
```json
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
```

## ⚠️ Points importants

1. **Mots de passe** - Actuellement en clair (à améliorer avec du hashing)
2. **Données** - Stockées localement sur l'appareil
3. **Partage** - Isolées par utilisateur, pas d'accès croisé
4. **Sauvegarde** - JSON stocké localement, pas de cloud

## 🛠️ Si quelque chose ne fonctionne pas

### L'app démarre en LoginPage
- ✅ Normal - aucun utilisateur n'est connecté
- Enregistrez un nouvel utilisateur

### L'historique est vide
- ✅ Normal pour un nouvel utilisateur
- Ajoutez des saisies dans HomePage

### Les données ne sont pas sauvegardées
- Vérifiez les logs dans la console
- Vérifiez les permissions de l'app

### Vous êtes bloqué dans une page
- Utilisez le bouton de navigation en bas
- Ou la flèche retour si disponible

## 📚 Documentation complète

Voir le fichier:
```
LOCAL_STORAGE_DOCUMENTATION.md
```

Pour plus de détails sur l'architecture et les APIs.

## 🎯 Prochaines étapes (optionnel)

Après avoir testé:
1. Ajouter le hachage des mots de passe
2. Connecter à un backend serveur
3. Ajouter la synchronisation cloud
4. Implémenter les statistiques avancées

## 💬 Questions fréquentes

**Q: Combien d'utilisateurs peuvent se connecter?**
A: Autant que vous le souhaitez - chacun a ses propres données isolées

**Q: Les données sont-elles sauvegardées automatiquement?**
A: Oui - après chaque action (enregistrement, modification)

**Q: Que se passe-t-il si je désinstallez l'app?**
A: Les données sont supprimées (c'est du stockage local)

**Q: Puis-je exporter mes données?**
A: Pas encore - à implémenter (accès aux fichiers JSON)

**Q: Comment réinitialiser complètement?**
A: Désinstaller et réinstaller l'app, ou supprimer les fichiers du répertoire Documents

---

**🎉 Vous êtes prêt! Lancez l'application et testez!**

```bash
flutter run
```
