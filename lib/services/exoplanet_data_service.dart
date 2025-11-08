import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/planet.dart';

class ExoplanetDataService {
  static List<Planet>? _cachedExoplanets;

  static Future<List<Planet>> loadExoplanets() async {
    if (_cachedExoplanets != null) {
      return _cachedExoplanets!;
    }

    try {
      final String raw = await rootBundle.loadString('assets/data/exoplanets.json');
      final List<dynamic> jsonList = json.decode(raw);
      _cachedExoplanets = jsonList.map((json) => Planet.fromJson(json)).toList();
      return _cachedExoplanets!;
    } catch (e) {
      print('Error loading exoplanets data: $e');
      // Return empty list if file loading fails
      return [];
    }
  }

  static void clearCache() {
    _cachedExoplanets = null;
  }
}

