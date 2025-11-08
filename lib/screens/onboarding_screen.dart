import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'main_app.dart';
import '../providers/app_providers.dart';
import '../services/preferences_service.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  int _currentPage = 0;
  final int _totalPages = 4;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: "Swipe to orbit",
      description: "Drag anywhere to rotate the system in 360°.",
      icon: Icons.rotate_right,
      animation: OnboardingAnimation.rotate,
      color: Color(0xFF5BCC80), // PRD accent green
    ),
    OnboardingPage(
      title: "Pinch to zoom",
      description: "Zoom into inner worlds or out to the giants.",
      icon: Icons.zoom_in,
      animation: OnboardingAnimation.zoom,
      color: Color(0xFF6AA7FF), // PRD informational blue
    ),
    OnboardingPage(
      title: "Tap to learn",
      description: "Tap a planet to open fact cards, missions, and trivia.",
      icon: Icons.touch_app,
      animation: OnboardingAnimation.tap,
      color: Color(0xFF5BCC80), // PRD accent green
    ),
    OnboardingPage(
      title: "Note on scale",
      description: "Sizes & distances are simplified for clarity; not to scale.",
      icon: Icons.info_outline,
      animation: OnboardingAnimation.info,
      color: Color(0xFF6AA7FF), // PRD informational blue
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    // Add haptic feedback
    HapticFeedback.lightImpact();
    
    if (_currentPage < _totalPages - 1) {
      setState(() {
        _currentPage++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.reset();
      _animationController.forward();
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    // Add haptic feedback
    HapticFeedback.lightImpact();
    
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _completeOnboarding() {
    // Save onboarding completion status
    _saveOnboardingComplete();
    
    // Navigate to main app
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainApp(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _skipOnboarding() {
    // Add haptic feedback
    HapticFeedback.mediumImpact();
    
    _saveOnboardingComplete();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const MainApp(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  Future<void> _saveOnboardingComplete() async {
    await PreferencesService.instance.markOnboardingCompleted();
    print('Onboarding completed and saved (persisted)');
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
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton(
                    onPressed: _skipOnboarding,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Color(0xFF6AA7FF), // PRD informational blue
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              
              // Page content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                    _animationController.reset();
                    _animationController.forward();
                  },
                  itemCount: _totalPages,
                  itemBuilder: (context, index) {
                    return _buildPage(_pages[index]);
                  },
                ),
              ),
              
              // Bottom navigation
              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon and animation
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: page.color.withOpacity(0.1),
                  border: Border.all(
                    color: page.color.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: _buildAnimation(page),
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Title
              Text(
                page.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Description
              Text(
                page.description,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF6AA7FF), // PRD informational blue
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimation(OnboardingPage page) {
    switch (page.animation) {
      case OnboardingAnimation.rotate:
        return _buildRotateAnimation(page);
      case OnboardingAnimation.zoom:
        return _buildZoomAnimation(page);
      case OnboardingAnimation.tap:
        return _buildTapAnimation(page);
      case OnboardingAnimation.info:
        return _buildInfoAnimation(page);
    }
  }

  Widget _buildRotateAnimation(OnboardingPage page) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * 2 * 3.14159,
          child: Icon(
            page.icon,
            size: 80,
            color: page.color,
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  Widget _buildZoomAnimation(OnboardingPage page) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.5),
      duration: const Duration(seconds: 1),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Icon(
            page.icon,
            size: 80,
            color: page.color,
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  Widget _buildTapAnimation(OnboardingPage page) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: 1.2),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.color.withOpacity(0.2),
            ),
            child: Icon(
              page.icon,
              size: 60,
              color: page.color,
            ),
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  Widget _buildInfoAnimation(OnboardingPage page) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Icon(
            page.icon,
            size: 80,
            color: page.color,
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous button
          if (_currentPage > 0)
            TextButton(
              onPressed: _previousPage,
              child: const Text(
                'Previous',
                style: TextStyle(
                  color: Color(0xFF6AA7FF), // PRD informational blue
                  fontSize: 16,
                ),
              ),
            )
          else
            const SizedBox(width: 80),
          
          // Page indicators
          Row(
            children: List.generate(_totalPages, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index == _currentPage
                      ? const Color(0xFF5BCC80) // PRD accent green
                      : const Color(0xFF6AA7FF).withOpacity(0.3), // PRD informational blue
                ),
              );
            }),
          ),
          
          // Next/Get Started button
          ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5BCC80), // PRD accent green
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              _currentPage == _totalPages - 1 ? 'Get Started' : 'Next',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final OnboardingAnimation animation;
  final Color color;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.animation,
    required this.color,
  });
}

enum OnboardingAnimation {
  rotate,
  zoom,
  tap,
  info,
}
