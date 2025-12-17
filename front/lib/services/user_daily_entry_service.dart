// ═══════════════════════════════════════════════════════════════════════════
// SERVICE DE STOCKAGE PER-USER - SAISIES QUOTIDIENNES
// ═══════════════════════════════════════════════════════════════════════════
//
// Service pour gérer le stockage persistant des saisies quotidiennes
// Chaque utilisateur a son propre fichier de données
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_application_1/models/daily_entry.dart';
import 'package:flutter_application_1/services/user_service.dart';

class UserDailyEntryService {
  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LE RÉPERTOIRE DE DONNÉES
  // ───────────────────────────────────────────────────────────────────────────
  static Future<Directory> _getApplicationDocumentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      print('path_provider error in UserDailyEntryService, falling back to systemTemp: $e');
      return Directory.systemTemp;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LE FICHIER DE SAISIES POUR L'UTILISATEUR COURANT
  // ───────────────────────────────────────────────────────────────────────────
  static Future<File> _getEntriesFile() async {
    final user = UserService.getCurrentUser();
    if (user == null) {
      throw Exception('No user logged in');
    }

    final dir = await _getApplicationDocumentsDirectory();
    final entriesDir = Directory('${dir.path}/.diabete_app/entries');
    
    // Créer le répertoire s'il n'existe pas
    if (!entriesDir.existsSync()) {
      entriesDir.createSync(recursive: true);
    }

    // Créer un fichier spécifique à l'utilisateur
    return File('${entriesDir.path}/${user.id}_entries.json');
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CHARGER TOUTES LES SAISIES DEPUIS LE STOCKAGE
  // ───────────────────────────────────────────────────────────────────────────
  static Future<List<DailyEntry>> _loadEntries() async {
    try {
      final file = await _getEntriesFile();
      if (!file.existsSync()) {
        return [];
      }

      final content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);
      
      return jsonData.map((entryData) => DailyEntry.fromMap(entryData as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Erreur lors du chargement des saisies: $e');
      return [];
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SAUVEGARDER TOUTES LES SAISIES
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> _saveEntries(List<DailyEntry> entries) async {
    try {
      final file = await _getEntriesFile();
      final jsonData = entries.map((entry) => entry.toMap()).toList();
      await file.writeAsString(jsonEncode(jsonData), flush: true);
    } catch (e) {
      print('Erreur lors de la sauvegarde des saisies: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SAUVEGARDER une nouvelle saisie
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> saveEntry(DailyEntry entry) async {
    try {
      final entries = await _loadEntries();
      entries.insert(0, entry);
      await _saveEntries(entries);
    } catch (e) {
      print('Erreur lors de la sauvegarde de la saisie: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // RÉCUPÉRER toutes les saisies
  // ───────────────────────────────────────────────────────────────────────────
  static Future<List<DailyEntry>> getAllEntries() async {
    try {
      final entries = await _loadEntries();
      return List.from(entries);
    } catch (e) {
      print('Erreur lors de la récupération des saisies: $e');
      return [];
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // METTRE À JOUR une saisie
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> updateEntry(DailyEntry entry) async {
    try {
      final entries = await _loadEntries();
      final index = entries.indexWhere((e) => e.id == entry.id);
      
      if (index != -1) {
        entries[index] = entry;
        await _saveEntries(entries);
      }
    } catch (e) {
      print('Erreur lors de la mise à jour de la saisie: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SUPPRIMER une saisie par ID
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> deleteEntry(String id) async {
    try {
      final entries = await _loadEntries();
      entries.removeWhere((entry) => entry.id == id);
      await _saveEntries(entries);
    } catch (e) {
      print('Erreur lors de la suppression de la saisie: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // EFFACER toutes les saisies de l'utilisateur courant
  // ───────────────────────────────────────────────────────────────────────────
  static Future<void> clearAllEntries() async {
    try {
      await _saveEntries([]);
    } catch (e) {
      print('Erreur lors de la suppression de toutes les saisies: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR UNE SAISIE PAR ID
  // ───────────────────────────────────────────────────────────────────────────
  static Future<DailyEntry?> getEntryById(String id) async {
    try {
      final entries = await _loadEntries();
      final entry = entries.firstWhere(
        (e) => e.id == id,
        orElse: () => null as dynamic,
      );
      return entry;
    } catch (e) {
      print('Erreur lors de la récupération de la saisie: $e');
      return null;
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // OBTENIR LES STATISTIQUES DE L'UTILISATEUR
  // ───────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getUserStatistics() async {
    try {
      final entries = await _loadEntries();

      if (entries.isEmpty) {
        return {
          'totalEntries': 0,
          'averageGlycemieMatinale': 0.0,
          'averageGlycemie2h': 0.0,
          'averageNovoRapid': 0.0,
          'averageLantus': 0.0,
        };
      }

      double totalGlycemieMatinale = 0;
      double totalGlycemie2h = 0;
      double totalNovoRapid = 0;
      double totalLantus = 0;
      int validMatinaleCount = 0;
      int valid2hCount = 0;
      int validNovoRapidCount = 0;
      int validLantusCount = 0;

      for (var entry in entries) {
        // Glycémie matinale
        try {
          final val = double.parse(entry.glycemieMatinale.replaceAll(',', '.'));
          totalGlycemieMatinale += val;
          validMatinaleCount++;
        } catch (e) {}

        // Glycémie 2h
        try {
          final val = double.parse(entry.glycemie2h.replaceAll(',', '.'));
          totalGlycemie2h += val;
          valid2hCount++;
        } catch (e) {}

        // NovoRapid
        try {
          final val = double.parse(entry.novoRapid.replaceAll(',', '.'));
          totalNovoRapid += val;
          validNovoRapidCount++;
        } catch (e) {}

        // Lantus
        try {
          final val = double.parse(entry.lantus.replaceAll(',', '.'));
          totalLantus += val;
          validLantusCount++;
        } catch (e) {}
      }

      return {
        'totalEntries': entries.length,
        'averageGlycemieMatinale': validMatinaleCount > 0 ? totalGlycemieMatinale / validMatinaleCount : 0.0,
        'averageGlycemie2h': valid2hCount > 0 ? totalGlycemie2h / valid2hCount : 0.0,
        'averageNovoRapid': validNovoRapidCount > 0 ? totalNovoRapid / validNovoRapidCount : 0.0,
        'averageLantus': validLantusCount > 0 ? totalLantus / validLantusCount : 0.0,
      };
    } catch (e) {
      print('Erreur lors du calcul des statistiques: $e');
      return {
        'totalEntries': 0,
        'averageGlycemieMatinale': 0.0,
        'averageGlycemie2h': 0.0,
        'averageNovoRapid': 0.0,
        'averageLantus': 0.0,
      };
    }
  }
}
