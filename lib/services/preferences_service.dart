import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static PreferencesService? _instance;
  static PreferencesService get instance => _instance ??= PreferencesService._internal();
  
  PreferencesService._internal();

  // In-memory cache for preferences
  Map<String, dynamic> _preferences = {};

  // Default preferences
  static const Map<String, dynamic> _defaultPreferences = {
    'onboarding_completed': false,
    'first_launch': true,
    'quiz_progress': {},
    'favorite_planets': [],
    'settings': {
      'notifications_enabled': true,
      'dark_mode_enabled': true,
      'volume_level': 0.7,
    },
  };

  /// Initialize preferences service
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Load stored values or defaults
      _preferences = Map<String, dynamic>.from(_defaultPreferences);
      _preferences['onboarding_completed'] = prefs.getBool('onboarding_completed') ?? false;
      _preferences['first_launch'] = prefs.getBool('first_launch') ?? true;
      // optional: load other settings later
      print('Preferences service initialized');
    } catch (e) {
      print('Error initializing preferences: $e');
      // Fallback to defaults
      _preferences = Map<String, dynamic>.from(_defaultPreferences);
    }
  }

  /// Get a preference value
  T? get<T>(String key) {
    return _preferences[key] as T?;
  }

  /// Set a preference value
  Future<void> set<T>(String key, T value) async {
    _preferences[key] = value;
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
    if (value is double) await prefs.setDouble(key, value);
    if (value is String) await prefs.setString(key, value);
    if (value is List<String>) await prefs.setStringList(key, value);
    print('Preference set: $key = $value');
  }

  /// Check if onboarding is completed
  bool get isOnboardingCompleted {
    return get<bool>('onboarding_completed') ?? false;
  }

  /// Mark onboarding as completed
  Future<void> markOnboardingCompleted() async {
    await set('onboarding_completed', true);
    await set('first_launch', false);
  }

  /// Check if this is the first launch
  bool get isFirstLaunch {
    return get<bool>('first_launch') ?? true;
  }

  /// Get quiz progress
  Map<String, dynamic> get quizProgress {
    return get<Map<String, dynamic>>('quiz_progress') ?? {};
  }

  /// Update quiz progress
  Future<void> updateQuizProgress(String quizId, Map<String, dynamic> progress) async {
    final currentProgress = quizProgress;
    currentProgress[quizId] = progress;
    await set('quiz_progress', currentProgress);
  }

  /// Get favorite planets
  List<String> get favoritePlanets {
    final favorites = get<List<dynamic>>('favorite_planets') ?? [];
    return favorites.cast<String>();
  }

  /// Add planet to favorites
  Future<void> addFavoritePlanet(String planetId) async {
    final favorites = favoritePlanets;
    if (!favorites.contains(planetId)) {
      favorites.add(planetId);
      await set('favorite_planets', favorites);
    }
  }

  /// Remove planet from favorites
  Future<void> removeFavoritePlanet(String planetId) async {
    final favorites = favoritePlanets;
    favorites.remove(planetId);
    await set('favorite_planets', favorites);
  }

  /// Get settings
  Map<String, dynamic> get settings {
    return get<Map<String, dynamic>>('settings') ?? _defaultPreferences['settings'];
  }

  /// Update a setting
  Future<void> updateSetting(String key, dynamic value) async {
    final currentSettings = settings;
    currentSettings[key] = value;
    await set('settings', currentSettings);
  }

  /// Get notification setting
  bool get notificationsEnabled {
    return settings['notifications_enabled'] ?? true;
  }

  /// Set notification setting
  Future<void> setNotificationsEnabled(bool enabled) async {
    await updateSetting('notifications_enabled', enabled);
  }

  /// Get dark mode setting
  bool get darkModeEnabled {
    return settings['dark_mode_enabled'] ?? true;
  }

  /// Set dark mode setting
  Future<void> setDarkModeEnabled(bool enabled) async {
    await updateSetting('dark_mode_enabled', enabled);
  }

  /// Get volume level
  double get volumeLevel {
    return (settings['volume_level'] ?? 0.7).toDouble();
  }

  /// Set volume level
  Future<void> setVolumeLevel(double level) async {
    await updateSetting('volume_level', level);
  }

  /// Reset all preferences to defaults
  Future<void> resetToDefaults() async {
    _preferences = Map<String, dynamic>.from(_defaultPreferences);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', false);
    await prefs.setBool('first_launch', true);
    print('Preferences reset to defaults');
  }

  /// Clear all data
  Future<void> clearAll() async {
    _preferences.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('All preferences cleared');
  }

  /// Export preferences (for debugging)
  Map<String, dynamic> exportPreferences() {
    return Map<String, dynamic>.from(_preferences);
  }

  /// Import preferences (for debugging)
  Future<void> importPreferences(Map<String, dynamic> data) async {
    _preferences = Map<String, dynamic>.from(data);
    // TODO: Save to persistent storage
    print('Preferences imported');
  }
}
