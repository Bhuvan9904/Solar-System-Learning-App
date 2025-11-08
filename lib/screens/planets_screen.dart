import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'planet_detail_screen.dart';
import '../models/planet.dart';
import '../services/planet_data_service.dart';
import '../services/exoplanet_data_service.dart';

class PlanetsScreen extends StatefulWidget {
  const PlanetsScreen({super.key});

  @override
  State<PlanetsScreen> createState() => _PlanetsScreenState();
}

class _PlanetsScreenState extends State<PlanetsScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  String selectedCategory = 'All';
  List<Planet> planets = [];
  List<Planet> exoplanets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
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
    
    _loadPlanets();
    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _loadPlanets() async {
    try {
      final loadedPlanets = await PlanetDataService.loadPlanets();
      final loadedExoplanets = await ExoplanetDataService.loadExoplanets();
      setState(() {
        planets = loadedPlanets;
        exoplanets = loadedExoplanets;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error loading planets: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B0E12),
        body: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFF12161D),
        foregroundColor: Colors.white,
        title: const Text(
          'Planets',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        elevation: 0,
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
                // Filter section
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryChip('All', selectedCategory == 'All'),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Terrestrial', selectedCategory == 'Terrestrial'),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Gas Giant', selectedCategory == 'Gas Giant'),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Ice Giant', selectedCategory == 'Ice Giant'),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Exoplanets', selectedCategory == 'Exoplanets'),
                        ],
                      ),
                    ),
                  ),
                ),
                // Content based on selected category
                ..._buildContentSections(),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Planet> _getFilteredPlanets(List<Planet> allPlanets) {
    if (selectedCategory == 'All') {
      return allPlanets;
    } else if (selectedCategory == 'Exoplanets') {
      return exoplanets;
    }
    return allPlanets.where((planet) => _getPlanetCategory(planet) == selectedCategory).toList();
  }

  List<Widget> _buildContentSections() {
    if (selectedCategory == 'All') {
      return [
        // Solar System Planets Section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              'Solar System Planets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final planet = planets[index];
                return _buildPlanetCard(context, planet, index);
              },
              childCount: planets.length,
            ),
          ),
        ),
        // Exoplanets Section
        if (exoplanets.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Text(
                'Exoplanets',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final planet = exoplanets[index];
                  return _buildPlanetCard(context, planet, index);
                },
                childCount: exoplanets.length,
              ),
            ),
          ),
        ],
      ];
    } else {
      // Single category view
      final filteredPlanets = _getFilteredPlanets(planets);
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final planet = filteredPlanets[index];
                return _buildPlanetCard(context, planet, index);
              },
              childCount: filteredPlanets.length,
            ),
          ),
        ),
      ];
    }
  }

  String _getPlanetCategory(Planet planet) {
    // Categorize planets based on their characteristics
    if (planet.orderFromSun <= 4) {
      return 'Terrestrial';
    } else if (planet.orderFromSun <= 6) {
      return 'Gas Giant';
    } else {
      return 'Ice Giant';
    }
  }

  Color _getPlanetColor(String planetName) {
    switch (planetName) {
      case 'Mercury':
        return const Color(0xFF8B7355);
      case 'Venus':
        return const Color(0xFFFFB347);
      case 'Earth':
        return const Color(0xFF4CAF50);
      case 'Mars':
        return const Color(0xFFFF5722);
      case 'Jupiter':
        return const Color(0xFFFF9800);
      case 'Saturn':
        return const Color(0xFFFFEB3B);
      case 'Uranus':
        return const Color(0xFF4FC3F7);
      case 'Neptune':
        return const Color(0xFF3F51B5);
      // Exoplanet colors
      case 'Proxima Centauri b':
        return const Color(0xFF9C27B0);
      case 'Kepler-452b':
        return const Color(0xFF00BCD4);
      case 'TRAPPIST-1e':
        return const Color(0xFFFF6B35);
      default:
        return const Color(0xFF6AA7FF);
    }
  }

  List<Color> _getPlanetGradient(String planetName) {
    switch (planetName) {
      case 'Mercury':
        return [const Color(0xFF8B7355), const Color(0xFFD4AF37)];
      case 'Venus':
        return [const Color(0xFFFFB347), const Color(0xFFFF8C42)];
      case 'Earth':
        return [const Color(0xFF4CAF50), const Color(0xFF66BB6A)];
      case 'Mars':
        return [const Color(0xFFFF5722), const Color(0xFFE64A19)];
      case 'Jupiter':
        return [const Color(0xFFFF9800), const Color(0xFFFFB74D)];
      case 'Saturn':
        return [const Color(0xFFFFEB3B), const Color(0xFFFFF176)];
      case 'Uranus':
        return [const Color(0xFF4FC3F7), const Color(0xFF81D4FA)];
      case 'Neptune':
        return [const Color(0xFF3F51B5), const Color(0xFF5C6BC0)];
      // Exoplanet gradients
      case 'Proxima Centauri b':
        return [const Color(0xFF9C27B0), const Color(0xFFBA68C8)];
      case 'Kepler-452b':
        return [const Color(0xFF00BCD4), const Color(0xFF4DD0E1)];
      case 'TRAPPIST-1e':
        return [const Color(0xFFFF6B35), const Color(0xFFFF8A65)];
      default:
        return [const Color(0xFF6AA7FF), const Color(0xFF81D4FA)];
    }
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          selectedCategory = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
            ? Theme.of(context).colorScheme.primary 
            : Theme.of(context).colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanetCard(BuildContext context, Planet planet, int index) {
    final planetColor = _getPlanetColor(planet.planet);
    final planetGradient = _getPlanetGradient(planet.planet);
    
    return Hero(
      tag: 'planet_${planet.planet}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => 
                  PlanetDetailScreen(planet: planet),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
                transitionDuration: const Duration(milliseconds: 300),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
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
                color: planetColor.withOpacity(0.3),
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
                         child: Padding(
               padding: const EdgeInsets.all(12),
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Flexible(
                     flex: 3,
                     child: Column(
                       children: [
                         // Planet image
                         Center(
                           child: Container(
                             width: 50,
                             height: 50,
                             decoration: BoxDecoration(
                               shape: BoxShape.circle,
                               boxShadow: [
                                                                BoxShadow(
                                 color: planetColor.withOpacity(0.3),
                                 blurRadius: 10,
                                 spreadRadius: 1,
                               ),
                               ],
                             ),
                             child: ClipOval(
                               child: Image.asset(
                                 planet.textureAsset,
                                 width: 50,
                                 height: 50,
                                 fit: BoxFit.contain,
                                 errorBuilder: (context, error, stackTrace) {
                                   print('Error loading image: ${planet.textureAsset} - $error');
                                   return Container(
                                     width: 50,
                                     height: 50,
                                     decoration: BoxDecoration(
                                       gradient: LinearGradient(
                                         begin: Alignment.topLeft,
                                         end: Alignment.bottomRight,
                                         colors: planetGradient,
                                       ),
                                       shape: BoxShape.circle,
                                     ),
                                     child: Icon(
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
                         const SizedBox(height: 8),
                         
                         // Planet name
                         Text(
                           planet.planet,
                           style: const TextStyle(
                             color: Colors.white,
                             fontWeight: FontWeight.bold,
                             fontSize: 14,
                           ),
                           textAlign: TextAlign.center,
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                         ),
                         const SizedBox(height: 4),
                         
                         // Description
                         Flexible(
                           child: Text(
                             planet.aka,
                             style: TextStyle(
                               color: Colors.white.withOpacity(0.8),
                               fontSize: 10,
                               height: 1.1,
                             ),
                             textAlign: TextAlign.center,
                             maxLines: 2,
                             overflow: TextOverflow.ellipsis,
                           ),
                         ),
                       ],
                     ),
                   ),
                   
                   Flexible(
                     flex: 2,
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         // Stats row
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             // Distance
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Icon(
                                   Icons.location_on,
                                   size: 10,
                                   color: Theme.of(context).colorScheme.primary,
                                 ),
                                 const SizedBox(height: 1),
                                                                Text(
                                 '${planet.facts.distanceAu} AU',
                                 style: TextStyle(
                                   color: Theme.of(context).colorScheme.primary,
                                   fontSize: 12,
                                   fontWeight: FontWeight.w600,
                                 ),
                               ),
                               ],
                             ),
                             // Moons
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.end,
                               children: [
                                 Icon(
                                   Icons.nights_stay,
                                   size: 10,
                                   color: const Color(0xFF6AA7FF),
                                 ),
                                 const SizedBox(height: 1),
                                                                Text(
                                 '${planet.moons.length}',
                                 style: const TextStyle(
                                   color: Color(0xFF6AA7FF),
                                   fontSize: 12,
                                   fontWeight: FontWeight.w600,
                                 ),
                               ),
                               ],
                             ),
                           ],
                         ),
                         const SizedBox(height: 8),
                         
                         // Category badge
                         Center(
                           child: Container(
                             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                             decoration: BoxDecoration(
                               color: planetColor.withOpacity(0.2),
                               borderRadius: BorderRadius.circular(6),
                             ),
                             child: Text(
                               planet.type == 'exoplanet' ? 'Exoplanet' : _getPlanetCategory(planet),
                               style: TextStyle(
                                 color: planetColor,
                                 fontSize: 10,
                                 fontWeight: FontWeight.w600,
                               ),
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                 ],
               ),
             ),
          ),
        ),
      ),
    );
  }
}
