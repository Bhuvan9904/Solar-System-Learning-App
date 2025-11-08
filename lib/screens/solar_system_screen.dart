import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'planet_detail_screen.dart';
import '../services/planet_data_service.dart';
class SolarSystemScreen extends StatefulWidget {
  const SolarSystemScreen({super.key});

  @override
  State<SolarSystemScreen> createState() => _SolarSystemScreenState();
}

class _SolarSystemScreenState extends State<SolarSystemScreen>
    with TickerProviderStateMixin {
  late AnimationController _orbitController;
  late AnimationController _parallaxController;
  late AnimationController _zoomController;
  
  // Separate animation controllers for each planet to have different speeds
  late List<AnimationController> _planetControllers;
  
   // Cache planet JSON to avoid fetching on every tap
  // Debounce navigation to prevent multiple pushes
  bool _isNavigating = false;

  double _zoomLevel = 1.0;
  Offset _panOffset = Offset.zero;
  double _initialZoom = 1.0;
  Offset _initialPan = Offset.zero;
  Offset _scaleStartFocal = Offset.zero;
  
  String? _selectedPlanet;
  bool _showPlanetInfo = false;
  bool _showSimpleView = false; // Alternative simple view
  
  final List<Map<String, dynamic>> planets = [
    {
      'name': 'Mercury',
      'image': 'assets/planet_images/mercury.png',
      'color': const Color(0xFF8B7355),
      'distance': 1.2, // Further from Sun to create visible gap
      'size': 15.0, // Much bigger for visibility
      'orbitSpeed': 1.0,
      'description': 'Closest planet to the Sun',
      'temperature': '167°C',
      'year': '88 Earth days',
      'gradient': [
        const Color(0xFFCD853F), // Sandy brown center
        const Color(0xFF8B7355), // Darker brown
        const Color(0xFF5D4E37), // Darkest brown edge
      ],
    },
    {
      'name': 'Venus',
      'image': 'assets/planet_images/venus.png',
      'color': const Color(0xFF87CEEB),
      'distance': 1.7, // Increase spacing from Mercury and Sun
      'size': 18.0, // Much bigger for visibility
      'orbitSpeed': 0.8,
      'description': 'Hottest planet in the solar system',
      'temperature': '464°C',
      'year': '225 Earth days',
      'gradient': [
        const Color(0xFFFFB347), // Golden yellow center
        const Color(0xFFE6A23C), // Orange
        const Color(0xFFCD853F), // Sandy brown edge
      ],
    },
    {
      'name': 'Earth',
      'image': 'assets/planet_images/earth.png',
      'color': const Color(0xFF4CAF50),
      'distance': 2.2, // Maintain progressive spacing
      'size': 20.0, // Much bigger for visibility
      'orbitSpeed': 0.6,
      'description': 'Our beautiful home planet',
      'temperature': '15°C',
      'year': '365 Earth days',
      'gradient': [
        const Color(0xFF4CAF50), // Green center (land)
        const Color(0xFF2196F3), // Blue (oceans)
        const Color(0xFF1976D2), // Darker blue edge
      ],
    },
    {
      'name': 'Mars',
      'image': 'assets/planet_images/mars.png',
      'color': const Color(0xFFFF4500),
      'distance': 2.8, // Ensure orbit clear of Sun and inner planets
      'size': 16.0, // Much bigger for visibility
      'orbitSpeed': 0.5,
      'description': 'The red planet',
      'temperature': '-65°C',
      'year': '687 Earth days',
      'gradient': [
        const Color(0xFFFF6347), // Tomato red center
        const Color(0xFFFF4500), // Orange red
        const Color(0xFFD32F2F), // Dark red edge
      ],
    },
    {
      'name': 'Jupiter',
      'image': 'assets/planet_images/jupiter.png',
      'color': const Color(0xFFFFD700),
      'distance': 3.6,
      'size': 35.0, // Biggest planet
      'orbitSpeed': 0.3,
      'description': 'Gas giant with Great Red Spot',
      'temperature': '-110°C',
      'year': '12 Earth years',
      'gradient': [
        const Color(0xFFFFD700), // Bright yellow center
        const Color(0xFFFFB74D), // Orange
        const Color(0xFFDAA520), // Golden rod
        const Color(0xFFCD853F), // Sandy brown edge
      ],
    },
    {
      'name': 'Saturn',
      'image': 'assets/planet_images/saturn.png',
      'color': const Color(0xFF9370DB),
      'distance': 4.3,
      'size': 30.0, // Big with rings
      'orbitSpeed': 0.25,
      'description': 'Beautiful ringed planet',
      'temperature': '-140°C',
      'year': '29 Earth years',
      'gradient': [
        const Color(0xFFFFB347), // Golden yellow center
        const Color(0xFFE6A23C), // Orange
        const Color(0xFFCD853F), // Sandy brown
        const Color(0xFF8B7355), // Dark brown edge
      ],
      'hasRings': true,
    },
    {
      'name': 'Uranus',
      'image': 'assets/planet_images/uranus.png',
      'color': const Color(0xFF40E0D0),
      'distance': 5.0,
      'size': 25.0, // Bigger for visibility
      'orbitSpeed': 0.2,
      'description': 'Tilted ice giant',
      'temperature': '-195°C',
      'year': '84 Earth years',
      'gradient': [
        const Color(0xFF87CEEB), // Sky blue center
        const Color(0xFF40E0D0), // Turquoise
        const Color(0xFF4FC3F7), // Light blue
        const Color(0xFF2196F3), // Blue edge
      ],
    },
    {
      'name': 'Neptune',
      'image': 'assets/planet_images/neptune.png',
      'color': const Color(0xFF4169E1),
      'distance': 5.8,
      'size': 24.0, // Bigger for visibility
      'orbitSpeed': 0.15,
      'description': 'Windiest planet',
      'temperature': '-200°C',
      'year': '165 Earth years',
      'gradient': [
        const Color(0xFF4FC3F7), // Light blue center
        const Color(0xFF2196F3), // Blue
        const Color(0xFF1976D2), // Dark blue
        const Color(0xFF0D47A1), // Darkest blue edge
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _orbitController = AnimationController(
      duration: const Duration(seconds: 60), // Base duration
      vsync: this,
    )..repeat();
    
    _parallaxController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _zoomController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    // Create separate controllers for each planet with different speeds
    _planetControllers = planets.map((planet) {
      final speed = planet['orbitSpeed'] as double;
      final duration = Duration(seconds: (60 / speed).round());
      return AnimationController(
        duration: duration,
        vsync: this,
      )..repeat();
    }).toList();

    // Preload planets data once to make navigation instant
    PlanetDataService.loadPlanets().then((data) {
      if (mounted) {
        setState(() {
        });
      }
    }).catchError((_) {
      // Ignore preload error; fallback will fetch on demand
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _parallaxController.dispose();
    _zoomController.dispose();
    for (final controller in _planetControllers) {
      controller.dispose();
    }
    super.dispose();
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFF12161D), // PRD card background
        foregroundColor: Colors.white,
        title: const Text(
          'Solar System',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,

      ),
      body: GestureDetector(
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        onTapDown: _onTapDown,
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 2.5,
              colors: [
                Color(0xFF0B0E12), // PRD background - Deep space black
                Color(0xFF001D3D), // Dark blue
                Color(0xFF003566), // Medium blue
                Color(0xFF1A1A2E), // Purple hint
              ],
              stops: [0.0, 0.4, 0.7, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Subtle star field
              _buildStarField(),
              
              // Solar System or Simple View
              if (_showSimpleView)
                _buildSimplePlanetView()
              else
                Center(
                  child: Transform.scale(
                    scale: _zoomLevel,
                    child: Transform.translate(
                      offset: _panOffset,
                      child: _buildSolarSystem(),
                    ),
                  ),
                ),
              
              // Clean control panel
              _buildControlsOverlay(),
              
              // Planet info overlay
              if (_showPlanetInfo && _selectedPlanet != null)
                _buildPlanetInfoPanel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarField() {
    return AnimatedBuilder(
      animation: _parallaxController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: StarFieldPainter(
            animation: _parallaxController.value,
            panOffset: _panOffset,
            zoomLevel: _zoomLevel,
          ),
        );
      },
    );
  }

  Widget _buildSolarSystem() {
    return AnimatedBuilder(
      animation: Listenable.merge(_planetControllers),
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: SolarSystemPainter(
            planetAnimations: _planetControllers.map((controller) => controller.value).toList(),
            planets: planets,
            selectedPlanet: _selectedPlanet,
            onPlanetTap: (planetName) {
              // Also navigate when the painter reports a tap
              final planet = planets.firstWhere((p) => p['name'] == planetName, orElse: () => <String, dynamic>{});
              if (planet.isNotEmpty) {
                _openPlanetDetail(planet);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildSimplePlanetView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Sun in center
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              ),
            ),
            child: const Icon(Icons.wb_sunny, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 40),
          
          // Planet grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: planets.length,
              itemBuilder: (context, index) {
                final planet = planets[index];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _openPlanetDetail(planet);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: (planet['gradient'] as List<Color>)
                            .map((color) => color.withOpacity(0.3))
                            .toList(),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: planet['color'].withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(2, 2),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                planet['image'] ?? 'assets/planet_images/earth.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: planet['gradient'] as List<Color>,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.public,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          planet['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanetInfoPanel() {
    final planet = planets.firstWhere((p) => p['name'] == _selectedPlanet);
    
    return Positioned(
      top: 100,
      right: 20,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF12161D).withOpacity(0.95), // PRD card background
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: planet['color'].withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Image.asset(
                        planet['image'] ?? 'assets/planet_images/earth.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: planet['gradient'] as List<Color>,
                              ),
                            ),
                            child: const Icon(
                              Icons.public,
                              color: Colors.white,
                              size: 20,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    planet['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _showPlanetInfo = false;
                      _selectedPlanet = null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              planet['description'],
              style: const TextStyle(
                color: Color(0xFF6AA7FF), // PRD informational blue
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Distance', '${planet['distance']} AU'),
            _buildInfoRow('Size', '${planet['size']}x Earth'),
            _buildInfoRow('Temperature', planet['temperature']),
            _buildInfoRow('Year', planet['year']),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF5BCC80), // PRD accent green
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
              child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF12161D).withOpacity(0.95), // PRD card background
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: Icons.zoom_out,
                  label: 'Zoom Out',
                  onPressed: _zoomOut,
                  tooltip: 'Zoom Out',
                ),
                _buildControlButton(
                  icon: Icons.refresh,
                  label: 'Reset',
                  onPressed: _resetView,
                  tooltip: 'Reset View',
                ),
                _buildControlButton(
                  icon: _planetControllers.any((controller) => controller.isAnimating)
                      ? Icons.pause 
                      : Icons.play_arrow,
                  label: _planetControllers.any((controller) => controller.isAnimating)
                      ? 'Pause' 
                      : 'Play',
                  onPressed: _toggleOrbitAnimation,
                  tooltip: _planetControllers.any((controller) => controller.isAnimating)
                      ? 'Pause Animation' 
                      : 'Play Animation',
                ),
                _buildControlButton(
                  icon: Icons.zoom_in,
                  label: 'Zoom In',
                  onPressed: _zoomIn,
                  tooltip: 'Zoom In',
                ),
              ],
            ),
            
            
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onPressed();
              },
              borderRadius: BorderRadius.circular(12),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }



  void _onTapDown(TapDownDetails details) {
    // Convert tap point back to untransformed canvas space to match orbit math
    final renderBox = context.findRenderObject() as RenderBox?;
    final Size canvasSize = renderBox?.size ?? MediaQuery.of(context).size;
    final Offset center = Offset(canvasSize.width / 2, canvasSize.height / 2);
    final Offset local = details.localPosition;
    // Inverse of: translated = X + pan; final = center + (translated - center) * zoom
    final Offset unscaled = center + (local - center) / _zoomLevel;
    final Offset adjusted = unscaled - _panOffset;
    final planet = _getPlanetAtPosition(adjusted, assumeUntransformed: true);
    if (planet != null) {
      HapticFeedback.lightImpact();
      _openPlanetDetail(planet);
    }
  }

  // Removed unused tap handler

  Map<String, dynamic>? _getPlanetAtPosition(Offset position, {bool assumeUntransformed = false}) {
    final renderBox = context.findRenderObject() as RenderBox?;
    final Size canvasSize = renderBox?.size ?? MediaQuery.of(context).size;
    final center = Offset(
      canvasSize.width / 2,
      canvasSize.height / 2,
    );
    
    Map<String, dynamic>? closestPlanet;
    double closestDistance = double.infinity;

    for (int i = 0; i < planets.length; i++) {
      final planet = planets[i];
      final baseOrbitRadius = planet['distance'] * 50; // same as painter
      final basePlanetSize = planet['size'];
      final planetAnimation = _planetControllers[i].value;
      
      // Calculate current planet position - ensure full circular orbits
      final angle = planetAnimation * 2 * math.pi;
      final untransformedCenter = Offset(
        center.dx + baseOrbitRadius * math.cos(angle),
        center.dy + baseOrbitRadius * math.sin(angle),
      );
      Offset planetCenter;
      double planetSize;
      if (assumeUntransformed) {
        planetCenter = untransformedCenter;
        planetSize = basePlanetSize;
      } else {
        // Apply same transform sequence as UI: translate then scale around screen center
        final translatedCenter = untransformedCenter + _panOffset;
        planetCenter = center + (translatedCenter - center) * _zoomLevel;
        planetSize = basePlanetSize * _zoomLevel;
      }
      
      // Strict hit test: inside the planet circle only, with small epsilon for tiny planets
      final double tapDistance = (position - planetCenter).distance;
      double effectiveRadius = planetSize;
      if (planetSize < 22) {
        effectiveRadius = planetSize + 4; // slight assist for tiny inner planets
      }
      if (tapDistance <= effectiveRadius) {
        // If multiple candidates (overlap), choose the closest center
        if (tapDistance < closestDistance) {
          closestDistance = tapDistance;
          closestPlanet = planet;
        }
      }
    }
    return closestPlanet;
  }

  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel * 1.2).clamp(0.1, 15.0); // Much higher zoom range
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel / 1.2).clamp(0.1, 15.0); // Much higher zoom range
    });
  }

  void _resetView() {
    setState(() {
      _zoomLevel = 1.0;
      _panOffset = Offset.zero;
      
      // Reset all planet positions to starting positions
      for (final controller in _planetControllers) {
        controller.reset();
        controller.repeat(); // Start moving again from the beginning
      }
      
      // Also reset other controllers
      _orbitController.reset();
      _orbitController.repeat();
      
      _parallaxController.reset();
      _parallaxController.repeat();
    });
  }

  void _toggleOrbitAnimation() {
    final bool isCurrentlyAnimating = _planetControllers.any((controller) => controller.isAnimating);
    
    if (isCurrentlyAnimating) {
      // Stop all planet animations
      for (final controller in _planetControllers) {
        controller.stop();
      }
      // Also stop the orbit controller for consistency
      _orbitController.stop();
    } else {
      // Start all planet animations
      for (final controller in _planetControllers) {
        controller.repeat();
      }
      // Also start the orbit controller for consistency
      _orbitController.repeat();
    }
    setState(() {});
  }



  void _onScaleStart(ScaleStartDetails details) {
    _initialZoom = _zoomLevel;
    _initialPan = _panOffset;
    _scaleStartFocal = details.focalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Natural mobile pinch: scale relative to gesture start with moderate bounds
      _zoomLevel = (_initialZoom * details.scale).clamp(0.5, 4.0);
      
      // Pan relative to gesture start to avoid abrupt jumps
      _panOffset = _initialPan + (details.focalPoint - _scaleStartFocal);
    });
  }

  Future<void> _openPlanetDetail(Map<String, dynamic> planet) async {
    if (_isNavigating) return; // debounce
    _isNavigating = true;
    try {
      final planets = await PlanetDataService.loadPlanets();
      final planetData = planets.firstWhere(
        (p) => p.planet.toLowerCase() == (planet['name'] as String).toLowerCase(),
        orElse: () => throw Exception('Planet not found'),
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlanetDetailScreen(planet: planetData),
          ),
        ).then((_) {
          _isNavigating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open planet: $e')),
        );
      }
    } finally {
      // Safety in case navigation did not happen
      if (mounted) {
        _isNavigating = false;
      }
    }
  }
}

class StarFieldPainter extends CustomPainter {
  final double animation;
  final Offset panOffset;
  final double zoomLevel;

  StarFieldPainter({
    required this.animation,
    required this.panOffset,
    required this.zoomLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42); // Fixed seed for consistent stars
    
    for (int i = 0; i < 80; i++) { // More stars like in the image
      final x = (random.nextDouble() * size.width + panOffset.dx * 0.01) % size.width;
      final y = (random.nextDouble() * size.height + panOffset.dy * 0.01) % size.height;
      
      // Vary star colors slightly (white, blue, yellow hints) - PRD theme
      final starColors = [
        Colors.white.withOpacity(0.3),
        const Color(0xFF6AA7FF).withOpacity(0.2), // PRD informational blue
        const Color(0xFF5BCC80).withOpacity(0.15), // PRD accent green hint
      ];
      final colorIndex = random.nextInt(starColors.length);
      
      final paint = Paint()
        ..color = starColors[colorIndex]
        ..style = PaintingStyle.fill;
      
      final radius = random.nextDouble() * 0.8 + 0.3; // Varied star sizes
      
      // Subtle parallax effect
      final parallaxX = x + math.sin(animation * math.pi * 0.5 + i) * 0.5;
      final parallaxY = y + math.cos(animation * math.pi * 0.5 + i) * 0.5;
      
      canvas.drawCircle(
        Offset(parallaxX, parallaxY),
        radius * zoomLevel.clamp(0.5, 2.0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(StarFieldPainter oldDelegate) {
    return oldDelegate.animation != animation ||
           oldDelegate.panOffset != panOffset ||
           oldDelegate.zoomLevel != zoomLevel;
  }
}

class SolarSystemPainter extends CustomPainter {
  final List<double> planetAnimations;
  final List<Map<String, dynamic>> planets;
  final String? selectedPlanet;
  final Function(String) onPlanetTap;
  // Hit-test support
  Offset? lastTapPosition;

  SolarSystemPainter({
    required this.planetAnimations,
    required this.planets,
    required this.selectedPlanet,
    required this.onPlanetTap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
             // Draw Sun with proportional size to planets
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD700), // Bright yellow center
          const Color(0xFFFFA500), // Orange
          const Color(0xFFFF6347), // Tomato red
        ],
        stops: [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 40));
    
    canvas.drawCircle(center, 40, sunPaint);
    
             // Draw planet orbits first (behind planets)
    for (final planet in planets) {
      final orbitRadius = planet['distance'] * 50; // Compact but visible orbits
      
      // Draw orbit path with PRD colors
      final orbitPaint = Paint()
        ..color = planet['distance'] > 2.0 
            ? const Color(0xFF2A3240).withOpacity(0.4) // PRD outer orbits
            : const Color(0xFF3B4658).withOpacity(0.6) // PRD inner orbits
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2; // Slightly thicker
      
      canvas.drawCircle(center, orbitRadius, orbitPaint);
    }
    
             // Draw planets
    for (int i = 0; i < planets.length; i++) {
      final planet = planets[i];
      final orbitRadius = planet['distance'] * 50; // Compact but visible orbits
      final planetSize = planet['size']; // Use actual size values
      final planetAnimation = planetAnimations[i];
       
             // Calculate planet position - ensure full circular orbits
      final angle = planetAnimation * 2 * math.pi;
      final planetX = center.dx + orbitRadius * math.cos(angle);
      final planetY = center.dy + orbitRadius * math.sin(angle);
      final planetCenter = Offset(planetX, planetY);
       
             // Add glow effect for selected planet and inner planets
      if (selectedPlanet == planet['name']) {
        final glowPaint = Paint()
          ..color = planet['color'].withOpacity(0.4)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(planetCenter, planetSize + 8, glowPaint);
      } else if (planet['distance'] <= 1.52) { // Inner planets (Mercury, Venus, Earth, Mars)
        // Add subtle glow for inner planets to make them more visible
        final glowPaint = Paint()
          ..color = planet['color'].withOpacity(0.2)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(planetCenter, planetSize + 3, glowPaint);
      }
       
             // Special handling for Saturn's rings
      if (planet['hasRings'] == true) {
        // Draw multiple light-colored rings for Saturn
        final ringColors = [
          const Color(0xFFE6E6FA).withOpacity(0.6), // Light lavender
          const Color(0xFFF0F8FF).withOpacity(0.5), // Alice blue
          const Color(0xFFF5F5F5).withOpacity(0.4), // White smoke
        ];
        
        for (int i = 0; i < ringColors.length; i++) {
          final ringPaint = Paint()
            ..color = ringColors[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 - (i * 0.3);
          
          final ringSize = planetSize * (2.0 + i * 0.4);
          final ringRect = Rect.fromCenter(
            center: planetCenter,
            width: ringSize,
            height: ringSize * 0.25,
          );
          canvas.drawOval(ringRect, ringPaint);
        }
      }
       
             // Draw planet with realistic gradient
      final gradientColors = planet['gradient'] as List<Color>? ?? 
          [planet['color'], planet['color'].withOpacity(0.6)];
      
      final planetPaint = Paint()
        ..shader = RadialGradient(
          colors: gradientColors,
          stops: List.generate(gradientColors.length, (i) => i / (gradientColors.length - 1)),
        ).createShader(Rect.fromCircle(center: planetCenter, radius: planetSize));
      
      // Add subtle shadow for depth (no white border)
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(planetCenter.dx + 2, planetCenter.dy + 2), 
        planetSize, 
        shadowPaint
      );
      
      canvas.drawCircle(planetCenter, planetSize, planetPaint);
      
             // Draw planet name with better positioning
       final textPainter = TextPainter(
         text: TextSpan(
           text: planet['name'],
           style: TextStyle(
             color: Colors.white,
             fontSize: 10,
             fontWeight: selectedPlanet == planet['name'] 
                 ? FontWeight.bold 
                 : FontWeight.normal,
             shadows: [
               Shadow(
                 color: Colors.black.withOpacity(0.8),
                 offset: const Offset(1, 1),
                 blurRadius: 2,
               ),
             ],
           ),
         ),
         textDirection: TextDirection.ltr,
       );
       textPainter.layout();
       textPainter.paint(
         canvas,
         Offset(
           planetCenter.dx - textPainter.width / 2,
           planetCenter.dy + planetSize + 6,
         ),
       );
    }
  }

  @override
  bool shouldRepaint(SolarSystemPainter oldDelegate) {
    return oldDelegate.planetAnimations != planetAnimations ||
           oldDelegate.selectedPlanet != selectedPlanet;
  }

  @override
  bool? hitTest(Offset position) {
    // Let parent decide; painter is not responsible for hit testing here
    return false;
  }
}
