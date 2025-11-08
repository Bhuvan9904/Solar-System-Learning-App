class Planet {
  final String planet;
  final String aka;
  final String type; // Added for exoplanets
  final int orderFromSun;
  final bool ringSystem;
  final PlanetFacts facts;
  final List<String> moons;
  final String funFact;
  final List<String> missions;
  final String textureAsset;
  final String discoveryDetails;
  final String surfaceDetails;
  final String atmosphereDetails;
  final List<MissionDetail> missionDetails;

  Planet({
    required this.planet,
    required this.aka,
    required this.type,
    required this.orderFromSun,
    required this.ringSystem,
    required this.facts,
    required this.moons,
    required this.funFact,
    required this.missions,
    required this.textureAsset,
    required this.discoveryDetails,
    required this.surfaceDetails,
    required this.atmosphereDetails,
    required this.missionDetails,
  });

  factory Planet.fromJson(Map<String, dynamic> json) => Planet(
    planet: json['planet'] ?? '',
    aka: json['aka'] ?? '',
    type: json['type'] ?? 'planet', // Default to 'planet' for solar system planets
    orderFromSun: json['order_from_sun'] ?? 0,
    ringSystem: json['ring_system'] ?? false,
    facts: PlanetFacts.fromJson(json['facts'] ?? {}),
    moons: (json['moons'] as List?)?.map((e) => e.toString()).toList() ?? [],
    funFact: json['fun_fact'] ?? '',
    missions: (json['missions'] as List?)?.map((e) => e.toString()).toList() ?? [],
    textureAsset: json['texture_asset'] ?? '',
    discoveryDetails: json['discovery_details'] ?? '',
    surfaceDetails: json['surface_details'] ?? '',
    atmosphereDetails: json['atmosphere_details'] ?? '',
    missionDetails: (json['mission_details'] as List? ?? [])
        .map((e) => MissionDetail.fromJson(e))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'planet': planet,
    'aka': aka,
    'type': type,
    'order_from_sun': orderFromSun,
    'ring_system': ringSystem,
    'facts': facts.toJson(),
    'moons': moons,
    'fun_fact': funFact,
    'missions': missions,
    'texture_asset': textureAsset,
    'discovery_details': discoveryDetails,
    'surface_details': surfaceDetails,
    'atmosphere_details': atmosphereDetails,
    'mission_details': missionDetails.map((e) => e.toJson()).toList(),
  };
}

class PlanetFacts {
  final int diameterKm;
  final double gravity;
  final double dayLengthHours;
  final double yearLengthDays;
  final double tiltDeg;
  final double distanceAu;
  final String atmosphere;

  PlanetFacts({
    required this.diameterKm,
    required this.gravity,
    required this.dayLengthHours,
    required this.yearLengthDays,
    required this.tiltDeg,
    required this.distanceAu,
    required this.atmosphere,
  });

  factory PlanetFacts.fromJson(Map<String, dynamic> json) => PlanetFacts(
    diameterKm: json['diameter_km'] ?? 0,
    gravity: (json['gravity_m_s2'] as num?)?.toDouble() ?? 0.0,
    dayLengthHours: (json['day_length_hours'] as num?)?.toDouble() ?? 0.0,
    yearLengthDays: (json['year_length_days'] as num?)?.toDouble() ?? 0.0,
    tiltDeg: (json['tilt_deg'] as num?)?.toDouble() ?? 0.0,
    distanceAu: (json['distance_from_sun_au'] as num?)?.toDouble() ?? 0.0,
    atmosphere: json['atmosphere'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'diameter_km': diameterKm,
    'gravity_m_s2': gravity,
    'day_length_hours': dayLengthHours,
    'year_length_days': yearLengthDays,
    'tilt_deg': tiltDeg,
    'distance_from_sun_au': distanceAu,
    'atmosphere': atmosphere,
  };
}

class MissionDetail {
  final String name;
  final String description;

  MissionDetail({
    required this.name,
    required this.description,
  });

  factory MissionDetail.fromJson(Map<String, dynamic> json) => MissionDetail(
    name: json['name'] ?? '',
    description: json['description'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
  };
}
