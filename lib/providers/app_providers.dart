import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/data_service.dart';
import '../services/preferences_service.dart';

part 'app_providers.g.dart';

// Data Service Provider
@riverpod
DataService dataService(DataServiceRef ref) {
  return DataService.instance;
}

// Preferences Service Provider
@riverpod
PreferencesService preferencesService(PreferencesServiceRef ref) {
  return PreferencesService.instance;
}

// Planets Provider
@riverpod
Future<List<Map<String, dynamic>>> planets(PlanetsRef ref) async {
  final dataService = ref.watch(dataServiceProvider);
  return await dataService.getPlanets();
}

// Quiz Questions Provider
@riverpod
Future<List<Map<String, dynamic>>> quizQuestions(QuizQuestionsRef ref) async {
  final dataService = ref.watch(dataServiceProvider);
  return await dataService.getQuizQuestions();
}

// Missions Provider
@riverpod
Future<List<Map<String, dynamic>>> missions(MissionsRef ref) async {
  final dataService = ref.watch(dataServiceProvider);
  return await dataService.getMissions();
}

// Quiz State Provider
@riverpod
class QuizState extends _$QuizState {
  @override
  QuizStateData build() {
    return const QuizStateData();
  }

  void startQuiz(String mode) {
    state = state.copyWith(
      isActive: true,
      mode: mode,
      currentQuestionIndex: 0,
      score: 0,
      totalQuestions: mode == 'quick' ? 5 : 10,
      startTime: DateTime.now(),
    );
  }

  void answerQuestion(bool isCorrect) {
    final newScore = isCorrect ? state.score + 1 : state.score;
    final nextQuestionIndex = state.currentQuestionIndex + 1;
    
    state = state.copyWith(
      score: newScore,
      currentQuestionIndex: nextQuestionIndex,
      isCompleted: nextQuestionIndex >= state.totalQuestions,
    );
  }

  void resetQuiz() {
    state = const QuizStateData();
  }

  void setCurrentQuestion(Map<String, dynamic> question) {
    state = state.copyWith(currentQuestion: question);
  }
}

// Quiz State Data Class
class QuizStateData {
  final bool isActive;
  final String? mode;
  final int currentQuestionIndex;
  final int score;
  final int totalQuestions;
  final bool isCompleted;
  final DateTime? startTime;
  final Map<String, dynamic>? currentQuestion;

  const QuizStateData({
    this.isActive = false,
    this.mode,
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.totalQuestions = 0,
    this.isCompleted = false,
    this.startTime,
    this.currentQuestion,
  });

  QuizStateData copyWith({
    bool? isActive,
    String? mode,
    int? currentQuestionIndex,
    int? score,
    int? totalQuestions,
    bool? isCompleted,
    DateTime? startTime,
    Map<String, dynamic>? currentQuestion,
  }) {
    return QuizStateData(
      isActive: isActive ?? this.isActive,
      mode: mode ?? this.mode,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      isCompleted: isCompleted ?? this.isCompleted,
      startTime: startTime ?? this.startTime,
      currentQuestion: currentQuestion ?? this.currentQuestion,
    );
  }

  double get accuracy {
    if (currentQuestionIndex == 0) return 0.0;
    return score / currentQuestionIndex;
  }

  Duration? get duration {
    if (startTime == null) return null;
    return DateTime.now().difference(startTime!);
  }
}

// User Preferences Provider
@riverpod
class UserPreferences extends _$UserPreferences {
  @override
  Future<UserPreferencesData> build() async {
    final preferencesService = ref.watch(preferencesServiceProvider);
    await preferencesService.initialize();
    
    return UserPreferencesData(
      isOnboardingCompleted: preferencesService.isOnboardingCompleted,
      isFirstLaunch: preferencesService.isFirstLaunch,
      notificationsEnabled: preferencesService.notificationsEnabled,
      darkModeEnabled: preferencesService.darkModeEnabled,
      volumeLevel: preferencesService.volumeLevel,
      quizProgress: preferencesService.quizProgress,
      favoritePlanets: preferencesService.favoritePlanets,
    );
  }

  Future<void> markOnboardingCompleted() async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.markOnboardingCompleted();
    ref.invalidateSelf();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.setNotificationsEnabled(enabled);
    ref.invalidateSelf();
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.setDarkModeEnabled(enabled);
    ref.invalidateSelf();
  }

  Future<void> setVolumeLevel(double level) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.setVolumeLevel(level);
    ref.invalidateSelf();
  }

  Future<void> addFavoritePlanet(String planetId) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.addFavoritePlanet(planetId);
    ref.invalidateSelf();
  }

  Future<void> removeFavoritePlanet(String planetId) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.removeFavoritePlanet(planetId);
    ref.invalidateSelf();
  }

  Future<void> updateQuizProgress(String quizId, Map<String, dynamic> progress) async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.updateQuizProgress(quizId, progress);
    ref.invalidateSelf();
  }

  Future<void> resetOnboarding() async {
    final preferencesService = ref.read(preferencesServiceProvider);
    await preferencesService.set('onboarding_completed', false);
    await preferencesService.set('first_launch', true);
    ref.invalidateSelf();
  }
}

// User Preferences Data Class
class UserPreferencesData {
  final bool isOnboardingCompleted;
  final bool isFirstLaunch;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final double volumeLevel;
  final Map<String, dynamic> quizProgress;
  final List<String> favoritePlanets;

  const UserPreferencesData({
    required this.isOnboardingCompleted,
    required this.isFirstLaunch,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.volumeLevel,
    required this.quizProgress,
    required this.favoritePlanets,
  });
}

// Solar System State Provider
@riverpod
class SolarSystemState extends _$SolarSystemState {
  @override
  SolarSystemStateData build() {
    return const SolarSystemStateData();
  }

  void setSelectedPlanet(String? planetId) {
    state = state.copyWith(selectedPlanetId: planetId);
  }

  void setCameraPosition(double yaw, double zoom) {
    state = state.copyWith(
      cameraYaw: yaw,
      cameraZoom: zoom,
    );
  }

  void setOrbitSpeed(OrbitSpeed speed) {
    state = state.copyWith(orbitSpeed: speed);
  }

  void setTimeSliderValue(DateTime? date) {
    state = state.copyWith(timeSliderValue: date);
  }

  void toggleCompareMode() {
    state = state.copyWith(isCompareMode: !state.isCompareMode);
  }

  void setComparePlanets(String? planetA, String? planetB) {
    state = state.copyWith(
      comparePlanetA: planetA,
      comparePlanetB: planetB,
    );
  }

  void resetCamera() {
    state = state.copyWith(
      cameraYaw: 0.0,
      cameraZoom: 1.0,
    );
  }
}

// Solar System State Data Class
class SolarSystemStateData {
  final String? selectedPlanetId;
  final double cameraYaw;
  final double cameraZoom;
  final OrbitSpeed orbitSpeed;
  final DateTime? timeSliderValue;
  final bool isCompareMode;
  final String? comparePlanetA;
  final String? comparePlanetB;

  const SolarSystemStateData({
    this.selectedPlanetId,
    this.cameraYaw = 0.0,
    this.cameraZoom = 1.0,
    this.orbitSpeed = OrbitSpeed.normal,
    this.timeSliderValue,
    this.isCompareMode = false,
    this.comparePlanetA,
    this.comparePlanetB,
  });

  SolarSystemStateData copyWith({
    String? selectedPlanetId,
    double? cameraYaw,
    double? cameraZoom,
    OrbitSpeed? orbitSpeed,
    DateTime? timeSliderValue,
    bool? isCompareMode,
    String? comparePlanetA,
    String? comparePlanetB,
  }) {
    return SolarSystemStateData(
      selectedPlanetId: selectedPlanetId ?? this.selectedPlanetId,
      cameraYaw: cameraYaw ?? this.cameraYaw,
      cameraZoom: cameraZoom ?? this.cameraZoom,
      orbitSpeed: orbitSpeed ?? this.orbitSpeed,
      timeSliderValue: timeSliderValue ?? this.timeSliderValue,
      isCompareMode: isCompareMode ?? this.isCompareMode,
      comparePlanetA: comparePlanetA ?? this.comparePlanetA,
      comparePlanetB: comparePlanetB ?? this.comparePlanetB,
    );
  }
}

// Orbit Speed Enum
enum OrbitSpeed {
  paused,
  normal,
  fast,
}

// App Theme Provider
@riverpod
class AppTheme extends _$AppTheme {
  @override
  AppThemeData build() {
    return const AppThemeData();
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void toggleDarkMode() {
    final newMode = state.themeMode == ThemeMode.dark 
        ? ThemeMode.light 
        : ThemeMode.dark;
    state = state.copyWith(themeMode: newMode);
  }
}

// App Theme Data Class
class AppThemeData {
  final ThemeMode themeMode;
  final bool useSystemTheme;

  const AppThemeData({
    this.themeMode = ThemeMode.dark,
    this.useSystemTheme = false,
  });

  AppThemeData copyWith({
    ThemeMode? themeMode,
    bool? useSystemTheme,
  }) {
    return AppThemeData(
      themeMode: themeMode ?? this.themeMode,
      useSystemTheme: useSystemTheme ?? this.useSystemTheme,
    );
  }
}

// Theme Mode Enum
enum ThemeMode {
  light,
  dark,
  system,
}
