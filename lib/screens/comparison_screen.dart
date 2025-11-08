import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> with TickerProviderStateMixin {
  String? selectedPlanet1;
  String? selectedPlanet2;
  String selectedCategory = 'Size';
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;


  final List<Map<String, dynamic>> planets = [
    {
      'name': 'Mercury',
      'image': 'assets/planet_images/mercury.png',
      'color': const Color(0xFF8B7355),
      'gradient': [const Color(0xFF8B7355), const Color(0xFFD4AF37)],
      'diameter': 4879,
      'mass': 0.055,
      'distance': 0.39,
      'year': 88,
      'day': 59,
      'moons': 0,
      'temperature': 167,
      'gravity': 0.38,
      'description': 'The smallest and innermost planet',
    },
    {
      'name': 'Venus',
      'image': 'assets/planet_images/venus.png',
      'color': const Color(0xFFFFB347),
      'gradient': [const Color(0xFFFFB347), const Color(0xFFFF8C42)],
      'diameter': 12104,
      'mass': 0.815,
      'distance': 0.72,
      'year': 225,
      'day': 243,
      'moons': 0,
      'temperature': 464,
      'gravity': 0.91,
      'description': 'The hottest planet in our solar system',
    },
    {
      'name': 'Earth',
      'image': 'assets/planet_images/earth.png',
      'color': const Color(0xFF4CAF50),
      'gradient': [const Color(0xFF4CAF50), const Color(0xFF66BB6A)],
      'diameter': 12742,
      'mass': 1.0,
      'distance': 1.0,
      'year': 365,
      'day': 1,
      'moons': 1,
      'temperature': 15,
      'gravity': 1.0,
      'description': 'Our home planet',
    },
    {
      'name': 'Mars',
      'image': 'assets/planet_images/mars.png',
      'color': const Color(0xFFFF5722),
      'gradient': [const Color(0xFFFF5722), const Color(0xFFE64A19)],
      'diameter': 6792,
      'mass': 0.107,
      'distance': 1.52,
      'year': 687,
      'day': 1.03,
      'moons': 2,
      'temperature': -65,
      'gravity': 0.38,
      'description': 'The red planet',
    },
    {
      'name': 'Jupiter',
      'image': 'assets/planet_images/jupiter.png',
      'color': const Color(0xFFFF9800),
      'gradient': [const Color(0xFFFF9800), const Color(0xFFFFB74D)],
      'diameter': 139820,
      'mass': 317.8,
      'distance': 5.2,
      'year': 4333,
      'day': 0.41,
      'moons': 95,
      'temperature': -110,
      'gravity': 2.34,
      'description': 'The largest planet',
    },
    {
      'name': 'Saturn',
      'image': 'assets/planet_images/saturn.png',
      'color': const Color(0xFFFFEB3B),
      'gradient': [const Color(0xFFFFEB3B), const Color(0xFFFFF176)],
      'diameter': 116460,
      'mass': 95.2,
      'distance': 9.5,
      'year': 10759,
      'day': 0.45,
      'moons': 146,
      'temperature': -140,
      'gravity': 0.93,
      'description': 'Known for its beautiful rings',
    },
    {
      'name': 'Uranus',
      'image': 'assets/planet_images/uranus.png',
      'color': const Color(0xFF4FC3F7),
      'gradient': [const Color(0xFF4FC3F7), const Color(0xFF81D4FA)],
      'diameter': 50724,
      'mass': 14.5,
      'distance': 19.2,
      'year': 30687,
      'day': 0.72,
      'moons': 27,
      'temperature': -195,
      'gravity': 0.89,
      'description': 'The ice giant',
    },
    {
      'name': 'Neptune',
      'image': 'assets/planet_images/neptune.png',
      'color': const Color(0xFF3F51B5),
      'gradient': [const Color(0xFF3F51B5), const Color(0xFF5C6BC0)],
      'diameter': 49244,
      'mass': 17.1,
      'distance': 30.1,
      'year': 60190,
      'day': 0.67,
      'moons': 16,
      'temperature': -200,
      'gravity': 1.12,
      'description': 'The windiest planet',
    },
  ];



  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _fadeController.forward();
    _slideController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Planet Comparison',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 26,
            letterSpacing: 0.5,
          ),
        ),
        actions: const [],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B0E12),
              Color(0xFF12161D),
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              slivers: [
                                // Planet Selection
                SliverToBoxAdapter(
                  child: _buildPlanetSelection(),
                ),
                
                const SliverToBoxAdapter(
                  child: SizedBox(height: 32),
                ),
                
                // Comparison Display
                SliverToBoxAdapter(
                  child: _buildComparisonDisplay(),
                ),
                
                const SliverToBoxAdapter(
                  child: SizedBox(height: 32),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  

  Widget _buildPlanetSelection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Use Column for smaller screens, Row for larger screens
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                // Stack vertically for smaller screens
                return Column(
                  children: [
                    _buildPlanetDropdown(
                      'Planet 1',
                      selectedPlanet1,
                      (value) => setState(() {
                        selectedPlanet1 = value;
                        // Clear Planet 2 if it's the same as the newly selected Planet 1
                        if (selectedPlanet2 == value) {
                          selectedPlanet2 = null;
                        }
                      }),
                    ),
                    const SizedBox(height: 16),
                    // VS Icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF5BCC80),
                            const Color(0xFF6AA7FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.compare_arrows,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPlanetDropdown(
                      'Planet 2',
                      selectedPlanet2,
                      (value) => setState(() => selectedPlanet2 = value),
                    ),
                  ],
                );
              } else {
                // Use row for larger screens
                return Row(
                  children: [
                    // Planet 1 Selection
                    Expanded(
                      child: _buildPlanetDropdown(
                        'Planet 1',
                        selectedPlanet1,
                        (value) => setState(() {
                          selectedPlanet1 = value;
                          // Clear Planet 2 if it's the same as the newly selected Planet 1
                          if (selectedPlanet2 == value) {
                            selectedPlanet2 = null;
                          }
                        }),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // VS Icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF5BCC80),
                            const Color(0xFF6AA7FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.compare_arrows,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Planet 2 Selection
                    Expanded(
                      child: _buildPlanetDropdown(
                        'Planet 2',
                        selectedPlanet2,
                        (value) => setState(() => selectedPlanet2 = value),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }





  Widget _buildPlanetDropdown(String label, String? selectedValue, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF12161D).withOpacity(0.9),
                const Color(0xFF1A1F2A).withOpacity(0.9),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF5BCC80).withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: selectedValue,
            onChanged: onChanged,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              hintText: 'Select a planet',
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            dropdownColor: const Color(0xFF12161D),
            style: const TextStyle(color: Colors.white),
            items: planets.where((planet) {
              // For Planet 2 dropdown, filter out the planet that's already selected in Planet 1
              if (label == 'Planet 2' && selectedPlanet1 != null && planet['name'] == selectedPlanet1) {
                return false; // Don't show this planet in Planet 2 dropdown
              }
              return true; // Show all other planets
            }).map((planet) {
              return DropdownMenuItem<String>(
                value: planet['name'],
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        planet['image'],
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: planet['gradient'] as List<Color>,
                              ),
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      planet['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }



  Widget _buildComparisonDisplay() {
    if (selectedPlanet1 == null || selectedPlanet2 == null) {
      return Container(
        padding: const EdgeInsets.all(48),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF12161D).withOpacity(0.9),
                    const Color(0xFF1A1F2A).withOpacity(0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF5BCC80).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.compare_arrows,
                    color: const Color(0xFF5BCC80),
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Two Planets',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose two planets from the dropdowns above to start comparing',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final planet1 = planets.firstWhere((p) => p['name'] == selectedPlanet1);
    final planet2 = planets.firstWhere((p) => p['name'] == selectedPlanet2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Planet Headers
          _buildPlanetHeaders(planet1, planet2),
          
          const SizedBox(height: 24),
          
          // Comparison Summary
          _buildComparisonSummary(planet1, planet2),
          
          const SizedBox(height: 24),
          
          // Detailed Comparison Table
          _buildDetailedComparisonTable(planet1, planet2),
        ],
      ),
    );
  }







  Widget _buildPlanetHeaders(Map<String, dynamic> planet1, Map<String, dynamic> planet2) {
    return Row(
      children: [
        Expanded(child: _buildPlanetHeader(planet1)),
        const SizedBox(width: 16),
        Expanded(child: _buildPlanetHeader(planet2)),
      ],
    );
  }

  Widget _buildPlanetHeader(Map<String, dynamic> planet) {
    return Container(
      height: 240, // Fixed height for both cards
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF12161D).withOpacity(0.9),
            const Color(0xFF1A1F2A).withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (planet['gradient'] as List<Color>)[0].withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      planet['image'],
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: planet['gradient'] as List<Color>,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.public,
                            color: Colors.white,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            planet['name'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            planet['description'],
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }







  Widget _buildComparisonSummary(Map<String, dynamic> planet1, Map<String, dynamic> planet2) {
    final value1 = _getPlanetDiameter(planet1);
    final value2 = _getPlanetDiameter(planet2);
    final ratio = value1 > 0 && value2 > 0 ? (value1 / value2) : 0.0;
    
    String summary = '';
    String insight = '';
    
    if (value1 > value2) {
      summary = '${planet1['name']} is ${_formatRatio(ratio)}x larger than ${planet2['name']}';
      insight = _getSizeInsight(planet1['name'], planet2['name'], ratio, true);
    } else if (value2 > value1) {
      summary = '${planet2['name']} is ${_formatRatio(ratio)}x larger than ${planet1['name']}';
      insight = _getSizeInsight(planet2['name'], planet1['name'], ratio, true);
    } else {
      summary = 'Both planets have similar size';
      insight = _getSizeInsight(planet1['name'], planet2['name'], 1.0, false);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1E3A8A).withOpacity(0.3),
            const Color(0xFF3B82F6).withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF5BCC80).withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5BCC80).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF5BCC80).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.analytics,
              color: Color(0xFF5BCC80),
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Comparison Summary',
            style: const TextStyle(
              color: Color(0xFF5BCC80),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            summary,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              insight,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedComparisonTable(Map<String, dynamic> planet1, Map<String, dynamic> planet2) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF12161D).withOpacity(0.9),
            const Color(0xFF1A1F2A).withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6AA7FF).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6AA7FF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.circle,
                  color: Color(0xFF6AA7FF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Size Comparison',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSizeComparisonRow(planet1, planet2, 'Diameter', _getPlanetDiameter(planet1), _getPlanetDiameter(planet2), const Color(0xFF6AA7FF)),
        ],
      ),
    );
  }

  Widget _buildSizeComparisonRow(Map<String, dynamic> planet1, Map<String, dynamic> planet2, String category, double value1, double value2, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0E12).withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              category,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 2,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: (planet1['gradient'] as List<Color>)[0].withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${_formatValue(value1)} km',
                  style: TextStyle(
                    color: (planet1['gradient'] as List<Color>)[0],
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: (planet2['gradient'] as List<Color>)[0].withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${_formatValue(value2)} km',
                  style: TextStyle(
                    color: (planet2['gradient'] as List<Color>)[0],
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSizeInsight(String largerPlanet, String smallerPlanet, double ratio, bool isDifferent) {
    if (!isDifferent) {
      final List<String> similarInsights = [
        'These planets are remarkably similar in size!',
        'Amazing how similar these worlds can be!',
        'Nature often creates patterns across different worlds.',
        'Both planets share this characteristic beautifully.',
        'A fascinating similarity between these celestial neighbors.',
      ];
      return similarInsights[DateTime.now().millisecondsSinceEpoch % similarInsights.length];
    }
    
    // Normalize ratio so it always represents how many times larger (> 1.0)
    final double effectiveRatio = ratio >= 1.0 ? ratio : (ratio == 0 ? 0 : 1 / ratio);
    
    if (effectiveRatio > 10) {
      final List<String> giantInsights = [
        '$largerPlanet is a true giant compared to $smallerPlanet!',
        '$largerPlanet absolutely dwarfs $smallerPlanet in size!',
        'The size difference between $largerPlanet and $smallerPlanet is astronomical!',
        '$largerPlanet could fit $smallerPlanet many times over!',
      ];
      return giantInsights[DateTime.now().millisecondsSinceEpoch % giantInsights.length];
    } else if (effectiveRatio > 2) {
      final List<String> significantInsights = [
        '$largerPlanet significantly dwarfs $smallerPlanet in size.',
        '$largerPlanet is noticeably larger than $smallerPlanet.',
        'Size difference reflects their different formation histories.',
        '$largerPlanet has a more substantial presence than $smallerPlanet.',
      ];
      return significantInsights[DateTime.now().millisecondsSinceEpoch % significantInsights.length];
    } else {
      final List<String> similarInsights = [
        'These planets are relatively similar in diameter.',
        'Size-wise, these worlds are quite comparable.',
        'Both planets have remarkably similar dimensions.',
        'The diameter difference is quite minimal between these worlds.',
      ];
      return similarInsights[DateTime.now().millisecondsSinceEpoch % similarInsights.length];
    }
  }

  double _getPlanetDiameter(Map<String, dynamic> planet) {
    return planet['diameter'].toDouble();
  }




  String _formatValue(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    } else if (value >= 1) {
      return value.toStringAsFixed(1);
    } else {
      return value.toStringAsFixed(3);
    }
  }

  String _formatRatio(double ratio) {
    if (ratio >= 10) {
      return ratio.toStringAsFixed(0);
    } else if (ratio >= 1) {
      return ratio.toStringAsFixed(1);
    } else {
      return (1 / ratio).toStringAsFixed(1);
    }
  }
}
