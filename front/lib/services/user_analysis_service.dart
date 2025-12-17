import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_application_1/services/user_service.dart';
// import 'package:flutter/material.dart';

class UserAnalysis {
  final String id;
  final String title;
  final String date;
  final String result;
  final String normalRange;
  final String status;
  final String? pdfPath;

  UserAnalysis({
    required this.id,
    required this.title,
    required this.date,
    required this.result,
    required this.normalRange,
    required this.status,
    this.pdfPath,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'date': date,
    'result': result,
    'normalRange': normalRange,
    'status': status,
    'pdfPath': pdfPath,
  };

  factory UserAnalysis.fromMap(Map<String, dynamic> map) => UserAnalysis(
    id: map['id'] ?? '',
    title: map['title'] ?? '',
    date: map['date'] ?? '',
    result: map['result'] ?? '',
    normalRange: map['normalRange'] ?? '',
    status: map['status'] ?? '',
    pdfPath: map['pdfPath'],
  );
}

class UserAnalysisService {
  static Future<Directory> _getApplicationDocumentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      return Directory.systemTemp;
    }
  }

  static Future<File> _getAnalysesFile() async {
    final user = UserService.getCurrentUser();
    if (user == null) throw Exception('No user logged in');
    final dir = await _getApplicationDocumentsDirectory();
    final analysesDir = Directory('${dir.path}/.diabete_app/analyses');
    if (!analysesDir.existsSync()) analysesDir.createSync(recursive: true);
    return File('${analysesDir.path}/${user.id}_analyses.json');
  }

  static Future<List<UserAnalysis>> _loadAnalyses() async {
    try {
      final file = await _getAnalysesFile();
      if (!file.existsSync()) return [];
      final content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);
      return jsonData.map((a) => UserAnalysis.fromMap(a as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> _saveAnalyses(List<UserAnalysis> analyses) async {
    try {
      final file = await _getAnalysesFile();
      final jsonData = analyses.map((a) => a.toMap()).toList();
      await file.writeAsString(jsonEncode(jsonData), flush: true);
    } catch (e) {}
  }

  static Future<void> saveAnalysis(UserAnalysis analysis) async {
    final analyses = await _loadAnalyses();
    analyses.insert(0, analysis);
    await _saveAnalyses(analyses);
  }

  static Future<List<UserAnalysis>> getAllAnalyses() async {
    return await _loadAnalyses();
  }
}
