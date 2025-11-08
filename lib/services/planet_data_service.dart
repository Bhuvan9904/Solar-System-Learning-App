import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/planet.dart';

class PlanetDataService {
  static List<Planet>? _cachedPlanets;

  static Future<List<Planet>> loadPlanets() async {
    if (_cachedPlanets != null) {
      return _cachedPlanets!;
    }

    try {
      final String raw = await rootBundle.loadString('assets/data/planets_clean.json');
      final List<dynamic> jsonList = json.decode(raw);
      _cachedPlanets = jsonList.map((json) => Planet.fromJson(json)).toList();
      return _cachedPlanets!;
    } catch (e) {
      print('Error loading planets data: $e');
      // Return fallback data if file loading fails
      return _getFallbackPlanets();
    }
  }

  static List<Planet> _getFallbackPlanets() {
    // Fallback data with basic information
    return [
      Planet(
        planet: 'Mercury',
        aka: 'Swift Planet',
        type: 'planet',
        orderFromSun: 1,
        ringSystem: false,
        facts: PlanetFacts(
          diameterKm: 4879,
          gravity: 3.70,
          dayLengthHours: 1407.5,
          yearLengthDays: 88.0,
          tiltDeg: 0.03,
          distanceAu: 0.39,
          atmosphere: 'Trace; oxygen, sodium, hydrogen',
        ),
        moons: [],
        funFact: 'A day on Mercury (sunrise to sunrise) is about 176 Earth days.',
        missions: ['Mariner 10 (1974–75)', 'MESSENGER (2011–2015)', 'BepiColombo (en route)'],
        textureAsset: 'assets/planet_images/mercury.png',
        discoveryDetails: 'Mercury has been known since ancient times due to its visibility as a morning and evening star.',
        surfaceDetails: 'Mercury\'s surface is similar to Earth\'s Moon, marked by numerous impact craters.',
        atmosphereDetails: 'Mercury does not have a traditional atmosphere but possesses a thin exosphere.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Venus',
        aka: 'Earth\'s Twin',
        type: 'planet',
        orderFromSun: 2,
        ringSystem: false,
        facts: PlanetFacts(
          diameterKm: 12104,
          gravity: 8.87,
          dayLengthHours: -5832.5,
          yearLengthDays: 224.7,
          tiltDeg: 177.3,
          distanceAu: 0.72,
          atmosphere: 'CO₂ with sulfuric acid clouds; extreme greenhouse',
        ),
        moons: [],
        funFact: 'Venus rotates backward—on Venus the Sun rises in the west.',
        missions: ['Venera (1960s–80s)', 'Magellan (1990–94)', 'Akatsuki (2015–)'],
        textureAsset: 'assets/planet_images/venus.png',
        discoveryDetails: 'Venus is one of the five brightest planets visible to the naked eye.',
        surfaceDetails: 'Venus has a surface composition marked by intense volcanism.',
        atmosphereDetails: 'Venus\'s atmosphere is primarily composed of carbon dioxide.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Earth',
        aka: 'The Blue Planet',
        type: 'planet',
        orderFromSun: 3,
        ringSystem: false,
        facts: PlanetFacts(
          diameterKm: 12742,
          gravity: 9.81,
          dayLengthHours: 23.93,
          yearLengthDays: 365.25,
          tiltDeg: 23.44,
          distanceAu: 1.0,
          atmosphere: 'Nitrogen–oxygen with trace gases',
        ),
        moons: ['Moon'],
        funFact: 'Earth is the densest planet in the Solar System.',
        missions: ['ISS (2000 to present)', 'EOS program', 'DSCOVR/EPIC'],
        textureAsset: 'assets/planet_images/earth.png',
        discoveryDetails: 'Earth is our home planet, known since the dawn of humanity.',
        surfaceDetails: 'Earth\'s surface is 71% covered by oceans.',
        atmosphereDetails: 'Earth\'s atmosphere is composed of 78% nitrogen, 21% oxygen.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Mars',
        aka: 'The Red Planet',
        type: 'planet',
        orderFromSun: 4,
        ringSystem: false,
        facts: PlanetFacts(
          diameterKm: 6792,
          gravity: 3.71,
          dayLengthHours: 24.62,
          yearLengthDays: 687.0,
          tiltDeg: 25.19,
          distanceAu: 1.52,
          atmosphere: 'Thin CO₂ with dust',
        ),
        moons: ['Phobos', 'Deimos'],
        funFact: 'Olympus Mons on Mars is the tallest volcano in the Solar System.',
        missions: ['Viking (1976)', 'Curiosity (2012–)', 'Perseverance (2021–)'],
        textureAsset: 'assets/planet_images/mars.png',
        discoveryDetails: 'Mars has been known since ancient times due to its distinctive reddish appearance.',
        surfaceDetails: 'The surface of Mars displays colors such as brown, gold, and tan.',
        atmosphereDetails: 'Mars has a thin atmosphere composed mainly of carbon dioxide.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Jupiter',
        aka: 'Gas Giant',
        type: 'planet',
        orderFromSun: 5,
        ringSystem: true,
        facts: PlanetFacts(
          diameterKm: 139820,
          gravity: 24.79,
          dayLengthHours: 9.93,
          yearLengthDays: 4332.6,
          tiltDeg: 3.13,
          distanceAu: 5.20,
          atmosphere: 'Hydrogen and helium with storms (Great Red Spot)',
        ),
        moons: ['Io', 'Europa', 'Ganymede', 'Callisto'],
        funFact: 'Ganymede, a moon of Jupiter, is larger than Mercury.',
        missions: ['Voyager (1979)', 'Galileo (1995–2003)', 'Juno (2016–)'],
        textureAsset: 'assets/planet_images/jupiter.png',
        discoveryDetails: 'Jupiter has been observed since ancient times due to its brightness and size.',
        surfaceDetails: 'As a gas giant, Jupiter does not have a true surface.',
        atmosphereDetails: 'Jupiter\'s atmosphere is a tapestry of colorful stripes and spots.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Saturn',
        aka: 'Ringed Giant',
        type: 'planet',
        orderFromSun: 6,
        ringSystem: true,
        facts: PlanetFacts(
          diameterKm: 116460,
          gravity: 10.44,
          dayLengthHours: 10.7,
          yearLengthDays: 10759.0,
          tiltDeg: 26.73,
          distanceAu: 9.58,
          atmosphere: 'Hydrogen and helium; spectacular ring system',
        ),
        moons: ['Titan', 'Enceladus', 'Rhea', 'Iapetus'],
        funFact: 'Saturn\'s moon Enceladus has geysers that vent water-ice.',
        missions: ['Voyager (1980–81)', 'Cassini–Huygens (2004–2017)', 'JWST observations'],
        textureAsset: 'assets/planet_images/saturn.png',
        discoveryDetails: 'Saturn has been known since ancient times.',
        surfaceDetails: 'As a gas giant, Saturn does not have a true surface.',
        atmosphereDetails: 'Saturn is blanketed with clouds appearing as faint stripes.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Uranus',
        aka: 'Ice Giant',
        type: 'planet',
        orderFromSun: 7,
        ringSystem: true,
        facts: PlanetFacts(
          diameterKm: 50724,
          gravity: 8.69,
          dayLengthHours: -17.24,
          yearLengthDays: 30687.0,
          tiltDeg: 97.77,
          distanceAu: 19.2,
          atmosphere: 'Hydrogen, helium, methane; pale blue-green',
        ),
        moons: ['Titania', 'Oberon', 'Umbriel', 'Ariel', 'Miranda'],
        funFact: 'Uranus rotates on its side with a tilt of ~98°.',
        missions: ['Voyager 2 (1986)', 'HST/JWST observations'],
        textureAsset: 'assets/planet_images/uranus.png',
        discoveryDetails: 'Uranus was discovered in 1781 by astronomer William Herschel.',
        surfaceDetails: 'As an ice giant, Uranus does not have a true surface.',
        atmosphereDetails: 'Uranus\' atmosphere is mostly hydrogen and helium.',
        missionDetails: [],
      ),
      Planet(
        planet: 'Neptune',
        aka: 'Windy Ice Giant',
        type: 'planet',
        orderFromSun: 8,
        ringSystem: true,
        facts: PlanetFacts(
          diameterKm: 49244,
          gravity: 11.15,
          dayLengthHours: 16.11,
          yearLengthDays: 60190.0,
          tiltDeg: 28.32,
          distanceAu: 30.05,
          atmosphere: 'Hydrogen, helium, methane; supersonic winds',
        ),
        moons: ['Triton', 'Nereid'],
        funFact: 'Neptune has the strongest winds recorded in the Solar System.',
        missions: ['Voyager 2 (1989)', 'HST/JWST observations'],
        textureAsset: 'assets/planet_images/neptune.png',
        discoveryDetails: 'Neptune was first recorded as a fixed star by Galileo.',
        surfaceDetails: 'Neptune does not have a solid surface.',
        atmosphereDetails: 'Neptune\'s atmosphere is primarily made up of hydrogen and helium.',
        missionDetails: [],
      ),
    ];
  }

  static void clearCache() {
    _cachedPlanets = null;
  }
}
