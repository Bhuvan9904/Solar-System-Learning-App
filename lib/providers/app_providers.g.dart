// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dataServiceHash() => r'3c2b40a1974b6591ad723b213bac6ecbdbfa4b4d';

/// See also [dataService].
@ProviderFor(dataService)
final dataServiceProvider = AutoDisposeProvider<DataService>.internal(
  dataService,
  name: r'dataServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dataServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DataServiceRef = AutoDisposeProviderRef<DataService>;
String _$preferencesServiceHash() =>
    r'1ea3b212d9f5520c6d39cca0036eafba0aa904e3';

/// See also [preferencesService].
@ProviderFor(preferencesService)
final preferencesServiceProvider =
    AutoDisposeProvider<PreferencesService>.internal(
      preferencesService,
      name: r'preferencesServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$preferencesServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PreferencesServiceRef = AutoDisposeProviderRef<PreferencesService>;
String _$planetsHash() => r'350f4f494b14ae55c2cd6533dda4a6b995909b7a';

/// See also [planets].
@ProviderFor(planets)
final planetsProvider =
    AutoDisposeFutureProvider<List<Map<String, dynamic>>>.internal(
      planets,
      name: r'planetsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$planetsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PlanetsRef = AutoDisposeFutureProviderRef<List<Map<String, dynamic>>>;
String _$quizQuestionsHash() => r'e28c2df17afdc4bea757325029acf14d434a4d6b';

/// See also [quizQuestions].
@ProviderFor(quizQuestions)
final quizQuestionsProvider =
    AutoDisposeFutureProvider<List<Map<String, dynamic>>>.internal(
      quizQuestions,
      name: r'quizQuestionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$quizQuestionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef QuizQuestionsRef =
    AutoDisposeFutureProviderRef<List<Map<String, dynamic>>>;
String _$missionsHash() => r'aa02ee7b974d3dfba1d06a97339cb3a466231474';

/// See also [missions].
@ProviderFor(missions)
final missionsProvider =
    AutoDisposeFutureProvider<List<Map<String, dynamic>>>.internal(
      missions,
      name: r'missionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$missionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MissionsRef = AutoDisposeFutureProviderRef<List<Map<String, dynamic>>>;
String _$quizStateHash() => r'1f7327a1b11e8d2fd0738347067086336a68a2c7';

/// See also [QuizState].
@ProviderFor(QuizState)
final quizStateProvider =
    AutoDisposeNotifierProvider<QuizState, QuizStateData>.internal(
      QuizState.new,
      name: r'quizStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$quizStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$QuizState = AutoDisposeNotifier<QuizStateData>;
String _$userPreferencesHash() => r'331aa76a9104cf88c2c419bc1f514a52693e3c67';

/// See also [UserPreferences].
@ProviderFor(UserPreferences)
final userPreferencesProvider =
    AutoDisposeAsyncNotifierProvider<
      UserPreferences,
      UserPreferencesData
    >.internal(
      UserPreferences.new,
      name: r'userPreferencesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$userPreferencesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$UserPreferences = AutoDisposeAsyncNotifier<UserPreferencesData>;
String _$solarSystemStateHash() => r'a8ca14c222da3927506b5ea0c84c1f53d7ae7ac6';

/// See also [SolarSystemState].
@ProviderFor(SolarSystemState)
final solarSystemStateProvider =
    AutoDisposeNotifierProvider<
      SolarSystemState,
      SolarSystemStateData
    >.internal(
      SolarSystemState.new,
      name: r'solarSystemStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$solarSystemStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SolarSystemState = AutoDisposeNotifier<SolarSystemStateData>;
String _$appThemeHash() => r'b736471d7c0432dbedb9f274c2677389a6eed0c8';

/// See also [AppTheme].
@ProviderFor(AppTheme)
final appThemeProvider =
    AutoDisposeNotifierProvider<AppTheme, AppThemeData>.internal(
      AppTheme.new,
      name: r'appThemeProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$appThemeHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AppTheme = AutoDisposeNotifier<AppThemeData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
