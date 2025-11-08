import 'dart:convert';
import 'package:flutter/services.dart';

class DataService {
  static DataService? _instance;
  static DataService get instance => _instance ??= DataService._internal();
  
  DataService._internal();

  // Cache for loaded data
  Map<String, dynamic>? _planetsData;
  Map<String, dynamic>? _quizData;
  Map<String, dynamic>? _missionsData;

  /// Load planets data from JSON file
  Future<Map<String, dynamic>> loadPlanetsData() async {
    if (_planetsData != null) return _planetsData!;
    
    try {
      final String response = await rootBundle.loadString('assets/data/planets.json');
      _planetsData = json.decode(response);
      return _planetsData!;
    } catch (e) {
      print('Error loading planets data: $e');
      rethrow;
    }
  }

  /// Load quiz questions data from JSON file
  Future<Map<String, dynamic>> loadQuizData() async {
    if (_quizData != null) return _quizData!;
    
    try {
      final String response = await rootBundle.loadString('assets/data/quiz_questions.json');
      _quizData = json.decode(response);
      return _quizData!;
    } catch (e) {
      print('Error loading quiz data: $e');
      rethrow;
    }
  }

  /// Load missions data from JSON file
  Future<Map<String, dynamic>> loadMissionsData() async {
    if (_missionsData != null) return _missionsData!;
    
    try {
      final String response = await rootBundle.loadString('assets/data/missions.json');
      _missionsData = json.decode(response);
      return _missionsData!;
    } catch (e) {
      print('Error loading missions data: $e');
      rethrow;
    }
  }

  /// Get all planets
  Future<List<Map<String, dynamic>>> getPlanets() async {
    final data = await loadPlanetsData();
    return List<Map<String, dynamic>>.from(data['planets']);
  }

  /// Get a specific planet by ID
  Future<Map<String, dynamic>?> getPlanetById(String planetId) async {
    final planets = await getPlanets();
    try {
      return planets.firstWhere((planet) => planet['id'] == planetId);
    } catch (e) {
      return null;
    }
  }

  /// Get all quiz questions
  Future<List<Map<String, dynamic>>> getQuizQuestions() async {
    final data = await loadQuizData();
    return List<Map<String, dynamic>>.from(data['quiz_questions']);
  }

  /// Get quiz questions by type
  Future<List<Map<String, dynamic>>> getQuizQuestionsByType(String type) async {
    final questions = await getQuizQuestions();
    return questions.where((question) => question['type'] == type).toList();
  }

  /// Get quiz questions by difficulty
  Future<List<Map<String, dynamic>>> getQuizQuestionsByDifficulty(String difficulty) async {
    final questions = await getQuizQuestions();
    return questions.where((question) => question['difficulty'] == difficulty).toList();
  }

  /// Get random quiz questions (for quiz mode)
  Future<List<Map<String, dynamic>>> getRandomQuizQuestions(int count) async {
    final questions = await getQuizQuestions();
    questions.shuffle();
    return questions.take(count).toList();
  }

  /// Get all missions
  Future<List<Map<String, dynamic>>> getMissions() async {
    final data = await loadMissionsData();
    return List<Map<String, dynamic>>.from(data['missions']);
  }

  /// Get missions by target planet
  Future<List<Map<String, dynamic>>> getMissionsByTarget(String target) async {
    final missions = await getMissions();
    return missions.where((mission) => mission['target'] == target).toList();
  }

  /// Get missions by agency
  Future<List<Map<String, dynamic>>> getMissionsByAgency(String agency) async {
    final missions = await getMissions();
    return missions.where((mission) => mission['agency'] == agency).toList();
  }

  /// Get missions by type
  Future<List<Map<String, dynamic>>> getMissionsByType(String type) async {
    final missions = await getMissions();
    return missions.where((mission) => mission['mission_type'] == type).toList();
  }

  /// Clear cache (useful for testing or memory management)
  void clearCache() {
    _planetsData = null;
    _quizData = null;
    _missionsData = null;
  }

  /// Get metadata about the data
  Future<Map<String, dynamic>> getDataMetadata() async {
    final planetsData = await loadPlanetsData();
    final quizData = await loadQuizData();
    final missionsData = await loadMissionsData();

    return {
      'planets': {
        'version': planetsData['metadata']['version'],
        'last_updated': planetsData['metadata']['last_updated'],
        'total_planets': (planetsData['planets'] as List).length,
      },
      'quiz': {
        'version': quizData['metadata']['version'],
        'last_updated': quizData['metadata']['last_updated'],
        'total_questions': quizData['metadata']['total_questions'],
        'question_types': quizData['metadata']['question_types'],
      },
      'missions': {
        'version': missionsData['metadata']['version'],
        'last_updated': missionsData['metadata']['last_updated'],
        'total_missions': (missionsData['missions'] as List).length,
      },
    };
  }
}
