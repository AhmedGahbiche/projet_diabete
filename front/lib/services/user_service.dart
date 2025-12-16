// ═══════════════════════════════════════════════════════════════════════════
// SERVICE UTILISATEUR
// ═══════════════════════════════════════════════════════════════════════════
//
// Service pour gérer les utilisateurs, l'authentification et la persistance des données
// Stockage local avec JSON
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_application_1/models/user.dart';
import 'package:uuid/uuid.dart';

class UserService {
  static const String _usersFileName = 'users.json';
  static const String _currentUserFileName = 'current_user.json';
  
  // Utilisateur actuellement connecté
  static User? _currentUser;

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LE RÉPERTOIRE DE DONNÉES
  // ───────────────────────────────────────────────────────────────────────────
  static Future<Directory> _getApplicationDocumentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      // Fallback: path_provider platform channel failed (e.g., running tests or plugin not registered)
      // Use system temp directory as a best-effort fallback so file operations still work.
      print('path_provider error, falling back to systemTemp: $e');
      return Directory.systemTemp;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LE FICHIER UTILISATEURS
  // ───────────────────────────────────────────────────────────────────────────
  static Future<File> _getUsersFile() async {
    final dir = await _getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/.diabete_app');
    try {
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }
    } catch (e) {
      print('Failed creating folder ${folder.path}: $e');
      // Fallback: create a temp file in system temp directory
      final tmp = Directory.systemTemp.createTempSync('diabete_app_');
      final fallbackFile = File('${tmp.path}/$_usersFileName');
      if (!await fallbackFile.exists()) {
        await fallbackFile.writeAsString(jsonEncode([]));
      }
      return fallbackFile;
    }

    final file = File('${folder.path}/$_usersFileName');
    try {
      if (!await file.exists()) {
        await file.writeAsString(jsonEncode([]));
      }
    } catch (e) {
      print('Error ensuring users file exists at ${file.path}: $e');
    }
    return file;
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LE FICHIER UTILISATEUR COURANT
  // ───────────────────────────────────────────────────────────────────────────
  static Future<File> _getCurrentUserFile() async {
    final dir = await _getApplicationDocumentsDirectory();
    return File('${dir.path}/$_currentUserFileName');
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CHARGER TOUS LES UTILISATEURS DEPUIS LE STOCKAGE
  // ───────────────────────────────────────────────────────────────────────────
  static Future<List<User>> _loadAllUsers() async {
    try {
      final file = await _getUsersFile();
      if (!file.existsSync()) {
        return [];
      }

      final content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);
      
      return jsonData.map((userData) => User.fromMap(userData as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Erreur lors du chargement des utilisateurs: $e');
      return [];
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SAUVEGARDER TOUS LES UTILISATEURS
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> _saveAllUsers(List<User> users) async {
    try {
      final file = await _getUsersFile();
      final jsonData = users.map((user) => user.toMap()).toList();
      await file.writeAsString(jsonEncode(jsonData), flush: true);
      // Debug log: confirm file written
      try {
        if (!file.existsSync()) {
          print('Warning: users.json was not created at ${file.path}');
        } else {
          print('users.json written: ${file.path} (${file.lengthSync()} bytes)');
        }
      } catch (_) {}
    } catch (e) {
      print('Erreur lors de la sauvegarde des utilisateurs: $e');
    }
  }

  // Debug helper: return a list of saved usernames and emails
  static Future<List<Map<String, String>>> listSavedAccounts() async {
    final users = await _loadAllUsers();
    return users.map((u) => {'username': u.username, 'email': u.email}).toList();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ENREGISTRER UN NOUVEL UTILISATEUR
  // ───────────────────────────────────────────────────────────────────────────
  static Future<bool> registerUser({
    required String username,
    required String email,
    required String password,
    required String dateOfBirth,
    required String gender,
  }) async {
    try {
      print('RegisterUser called: username=$username email=$email dateOfBirth=$dateOfBirth gender=$gender');
      // Charger les utilisateurs existants
      final users = await _loadAllUsers();
      print('Loaded ${users.length} existing users');

      // Vérifier si l'utilisateur existe déjà
      if (users.any((u) => u.username == username)) {
        print('Username already exists');
        return false;
      }

      if (users.any((u) => u.email == email)) {
        print('Email already exists');
        return false;
      }

      // Créer un nouvel utilisateur
      final newUser = User(
        id: const Uuid().v4(),
        username: username,
        email: email,
        password: password, // En production, hasher le mot de passe
        dateOfBirth: dateOfBirth,
        gender: gender,
        name: username, // Utiliser le username comme nom par défaut
        age: _calculateAge(dateOfBirth),
      );

      // Ajouter le nouvel utilisateur à la liste
      users.add(newUser);

      // Sauvegarder la liste mise à jour
      await _saveAllUsers(users);
      print('Saved ${users.length} users after registration');

      // Définir comme utilisateur courant
      _currentUser = newUser;
      await _saveCurrentUser(newUser);

      return true;
    } catch (e) {
      print('Erreur lors de l\'enregistrement: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SE CONNECTER
  // ───────────────────────────────────────────────────────────────────────────
  static Future<bool> loginUser({
    required String username,
    required String password,
  }) async {
    try {
      final users = await _loadAllUsers();

      // Support login by username OR email (user may enter email in login field)
      final identifier = username.trim();
      final matching = users.where((u) =>
        (u.username.toLowerCase() == identifier.toLowerCase() || u.email.toLowerCase() == identifier.toLowerCase())
        && u.password == password
      ).toList();
      if (matching.isEmpty) {
        print('Invalid username/email or password');
        return false;
      }

      final user = matching.first;

      // Définir comme utilisateur courant
      _currentUser = user;
      await _saveCurrentUser(user);

      return true;
    } catch (e) {
      print('Erreur lors de la connexion: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CHARGER L'UTILISATEUR COURANT
  // ───────────────────────────────────────────────────────────────────────────
  static Future<User?> loadCurrentUser() async {
    try {
      final file = await _getCurrentUserFile();
      if (!file.existsSync()) {
        return null;
      }

      final content = await file.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;
      _currentUser = User.fromMap(jsonData);

      return _currentUser;
    } catch (e) {
      print('Erreur lors du chargement de l\'utilisateur courant: $e');
      return null;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SAUVEGARDER L'UTILISATEUR COURANT
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> _saveCurrentUser(User user) async {
    try {
      final file = await _getCurrentUserFile();
      await file.writeAsString(jsonEncode(user.toMap()), flush: true);
      _currentUser = user;
    } catch (e) {
      print('Erreur lors de la sauvegarde de l\'utilisateur courant: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR L'UTILISATEUR COURANT
  // ───────────────────────────────────────────────────────────────────────────
  static User? getCurrentUser() {
    return _currentUser;
  }

  // ───────────────────────────────────────────────────────────────────────────
  // METTRE À JOUR LE PROFIL UTILISATEUR
  // ───────────────────────────────────────────────────────────────────────────
  static Future<bool> updateUserProfile({
    required String name,
    required String age,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String postalCode,
    required String gender,
  }) async {
    try {
      if (_currentUser == null) {
        return false;
      }

      // Mettre à jour l'utilisateur courant
      final updatedUser = _currentUser!.copyWith(
        name: name,
        age: age,
        email: email,
        phone: phone,
        address: address,
        city: city,
        postalCode: postalCode,
        gender: gender,
      );

      // Charger tous les utilisateurs
      final users = await _loadAllUsers();

      // Trouver et remplacer l'utilisateur
      final index = users.indexWhere((u) => u.id == _currentUser!.id);
      if (index != -1) {
        users[index] = updatedUser;
      } else {
        return false;
      }

      // Sauvegarder
      await _saveAllUsers(users);
      await _saveCurrentUser(updatedUser);

      return true;
    } catch (e) {
      print('Erreur lors de la mise à jour du profil: $e');
      return false;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // DÉCONNEXION
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    try {
      final file = await _getCurrentUserFile();
      if (file.existsSync()) {
        await file.delete();
      }
      _currentUser = null;
    } catch (e) {
      print('Erreur lors de la déconnexion: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CALCULER L'ÂGE À PARTIR DE LA DATE DE NAISSANCE
  // ───────────────────────────────────────────────────────────────────────────
  static String _calculateAge(String dateOfBirthStr) {
    try {
      final dateOfBirth = DateTime.parse(dateOfBirthStr);
      final now = DateTime.now();
      var age = now.year - dateOfBirth.year;
      final monthDifference = now.month - dateOfBirth.month;
      if (monthDifference < 0 || (monthDifference == 0 && now.day < dateOfBirth.day)) {
        age--;
      }
      return age.toString();
    } catch (e) {
      return '0';
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // VÉRIFIER SI UN UTILISATEUR EST CONNECTÉ
  // ───────────────────────────────────────────────────────────────────────────
  static bool isLoggedIn() {
    return _currentUser != null;
  }
}
