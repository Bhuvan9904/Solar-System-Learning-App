import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'main_app.dart';
import 'onboarding_screen.dart';
import '../providers/app_providers.dart';
import '../services/preferences_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _sunController;
  late AnimationController _planetController;
  late Animation<double> _sunAnimation;
  late Animation<double> _planetAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Sun rotation animation
    _sunController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _sunAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159,
    ).animate(CurvedAnimation(
      parent: _sunController,
      curve: Curves.linear,
    ));

    // Planet orbit animation
    _planetController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _planetAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159,
    ).animate(CurvedAnimation(
      parent: _planetController,
      curve: Curves.easeInOut,
    ));

    // Fade animation for text
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _planetController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    ));

    // Start animations
    _sunController.repeat();
    _planetController.forward();

    // Navigate to appropriate screen after 3 seconds
    Timer(const Duration(seconds: 3), () {
      _navigateToAppropriateScreen();
    });
  }

  void _navigateToAppropriateScreen() {
    // Show onboarding only if it's truly first launch and not completed
    final completed = PreferencesService.instance.isOnboardingCompleted;
    final firstLaunch = PreferencesService.instance.isFirstLaunch;
    final showOnboarding = firstLaunch && !completed;
    final target = showOnboarding ? const OnboardingScreen() : const MainApp();
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => target,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _sunController.dispose();
    _planetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E12), // PRD background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B0E12), // PRD background
              Color(0xFF12161D), // PRD card background
              Color(0xFF0B0E12), // PRD background
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Solar System Animation
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Sun
                    AnimatedBuilder(
                      animation: _sunAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _sunAnimation.value,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [
                                  Color(0xFFFFD700),
                                  Color(0xFFFF8C00),
                                  Color(0xFFFF4500),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFD700).withOpacity(0.6),
                                  blurRadius: 30,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    
                    // Planet orbit
                    AnimatedBuilder(
                      animation: _planetAnimation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _planetAnimation.value,
                          child: Transform.translate(
                            offset: const Offset(0, -60),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF87CEEB),
                                    Color(0xFF4682B4),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF87CEEB).withOpacity(0.5),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // App Title with fade animation
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: const Text(
                      'Solar System Explorer',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 10),
              
              // Subtitle with fade animation
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: const Text(
                                             'Learn, Explore, Quiz',
                       style: TextStyle(
                         fontSize: 16,
                         color: Color(0xFF6AA7FF), // PRD informational blue
                         letterSpacing: 1,
                       ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 60),
              
              // Loading indicator
                             const CircularProgressIndicator(
                 valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5BCC80)), // PRD accent green
                 strokeWidth: 3,
               ),
            ],
          ),
        ),
      ),
    );
  }
}
