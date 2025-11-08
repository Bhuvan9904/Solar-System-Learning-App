import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/planet.dart';

class PlanetDetailScreen extends StatefulWidget {
  final Planet planet;

  const PlanetDetailScreen({super.key, required this.planet});

  @override
  State<PlanetDetailScreen> createState() => _PlanetDetailScreenState();
}

class _PlanetDetailScreenState extends State<PlanetDetailScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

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
      end: 1.1,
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
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),

      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0B0E12),
              const Color(0xFF12161D),
              _getPlanetColor(widget.planet.planet).withOpacity(0.1),
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              slivers: [
                // Hero Planet Section
                SliverToBoxAdapter(
                  child: _buildHeroSection(),
                ),
                
                // Quick Facts Grid
                SliverToBoxAdapter(
                  child: _buildQuickFactsSection(),
                ),
                
                // Fun Fact Section
                SliverToBoxAdapter(
                  child: _buildFunFactSection(),
                ),
                
                // Missions Section
                SliverToBoxAdapter(
                  child: _buildMissionsSection(),
                ),
                
                // Educational Content
                SliverToBoxAdapter(
                  child: _buildEducationalSection(),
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

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Animated Planet Image
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      widget.planet.textureAsset,
                      width: 140,
                      height: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _getPlanetGradient(widget.planet.planet),
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.public,
                            color: Colors.white,
                            size: 70,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // Planet Name
          Text(
            widget.planet.planet,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Description
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text(
              widget.planet.aka,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFactsSection() {
    final facts = [
      {'label': 'Distance from Sun', 'value': '${widget.planet.facts.distanceAu} AU', 'icon': Icons.location_on, 'color': const Color(0xFF5BCC80)},
      {'label': 'Diameter', 'value': '${widget.planet.facts.diameterKm} km', 'icon': Icons.circle, 'color': const Color(0xFF6AA7FF)},
      {'label': 'Year Length', 'value': '${widget.planet.facts.yearLengthDays} days', 'icon': Icons.calendar_today, 'color': const Color(0xFFFFD700)},
      {'label': 'Day Length', 'value': widget.planet.planet == 'Venus' ? '${widget.planet.facts.dayLengthHours.abs()} hours (retrograde)' : '${widget.planet.facts.dayLengthHours} hours', 'icon': Icons.access_time, 'color': const Color(0xFFFF6B6B)},
      {'label': 'Number of Moons', 'value': '${widget.planet.moons.length}', 'icon': Icons.satellite, 'color': const Color(0xFF9C27B0)},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Quick Facts', Icons.info_outline),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.9,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: facts.length,
            itemBuilder: (context, index) {
              final fact = facts[index];
              return _buildFactCard(fact);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFactCard(Map<String, dynamic> fact) {
    return Container(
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: fact['color'].withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                fact['icon'],
                color: fact['color'],
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              fact['label'],
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              fact['value'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFunFactSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Did You Know?', Icons.lightbulb_outline),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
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
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.star,
                    color: Color(0xFFFFD700),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.planet.funFact,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Exploration Missions', Icons.rocket_launch),
          const SizedBox(height: 16),
          ...widget.planet.missionDetails.map((mission) => _buildMissionCard(mission)),
        ],
      ),
    );
  }

  Widget _buildMissionCard(MissionDetail mission) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5BCC80).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.rocket_launch,
                    color: Color(0xFF5BCC80),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    mission.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              mission.description,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationalSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Learn More', Icons.school_outlined),
          const SizedBox(height: 16),
          if (widget.planet.atmosphereDetails.isNotEmpty)
            _buildInfoCard(
              'Atmosphere',
              widget.planet.atmosphereDetails,
              Icons.cloud_outlined,
              const Color(0xFF6AA7FF),
            ),
          if (widget.planet.atmosphereDetails.isNotEmpty && widget.planet.surfaceDetails.isNotEmpty)
            const SizedBox(height: 12),
          if (widget.planet.surfaceDetails.isNotEmpty)
            _buildInfoCard(
              'Surface',
              widget.planet.surfaceDetails,
              Icons.landscape_outlined,
              const Color(0xFF5BCC80),
            ),
          if (widget.planet.surfaceDetails.isNotEmpty && widget.planet.discoveryDetails.isNotEmpty)
            const SizedBox(height: 12),
          if (widget.planet.discoveryDetails.isNotEmpty)
            _buildInfoCard(
              'Discovery',
              widget.planet.discoveryDetails,
              Icons.visibility_outlined,
              const Color(0xFFFFD700),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon, Color color) {
    return Container(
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final planetColor = _getPlanetColor(widget.planet.planet);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: planetColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: planetColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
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
      default:
        return [const Color(0xFF6AA7FF), const Color(0xFF81D4FA)];
    }
  }

}
