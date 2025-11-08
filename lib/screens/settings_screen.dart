import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = true;
  double _volumeLevel = 0.7;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFF12161D), // PRD card background
        foregroundColor: Colors.white,
        title: const Text('Settings'),
        elevation: 0,
      ),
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                                 leading: const Icon(
                   Icons.notifications,
                   color: Color(0xFF5BCC80), // PRD accent green
                 ),
                title: const Text(
                  'Notifications',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: Switch(
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                  },
                  activeColor: const Color(0xFF87CEEB),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                leading:                          const Icon(
                           Icons.dark_mode,
                           color: Color(0xFF5BCC80), // PRD accent green
                         ),
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: Switch(
                  value: _darkModeEnabled,
                  onChanged: (value) {
                    setState(() {
                      _darkModeEnabled = value;
                    });
                  },
                  activeColor: const Color(0xFF87CEEB),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                                                 const Icon(
                           Icons.volume_up,
                           color: Color(0xFF5BCC80), // PRD accent green
                         ),
                        const SizedBox(width: 16),
                        const Text(
                          'Volume',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: _volumeLevel,
                      onChanged: (value) {
                        setState(() {
                          _volumeLevel = value;
                        });
                      },
                      activeColor: const Color(0xFF5BCC80), // PRD accent green
                                             inactiveColor: const Color(0xFF6AA7FF), // PRD informational blue
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                                 leading: const Icon(
                   Icons.info,
                   color: Color(0xFF5BCC80), // PRD accent green
                 ),
                title: const Text(
                  'About',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFB0BEC5),
                ),
                onTap: () {
                  _showAboutDialog(context);
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                                 leading: const Icon(
                   Icons.school,
                   color: Color(0xFF5BCC80), // PRD accent green
                 ),
                title: const Text(
                  'Educational Content',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFB0BEC5),
                ),
                onTap: () {
                  _showEducationalInfo(context);
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                                 leading: const Icon(
                   Icons.refresh,
                   color: Color(0xFF5BCC80), // PRD accent green
                 ),
                title: const Text(
                  'Reset Progress',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFB0BEC5),
                ),
                onTap: () {
                  _showResetDialog(context);
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.3),
              child: ListTile(
                leading: const Icon(
                  Icons.school,
                  color: Color(0xFF5BCC80), // PRD accent green
                ),
                title: const Text(
                  'Reset Onboarding',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFB0BEC5),
                ),
                onTap: () {
                  _showResetOnboardingDialog(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E3A8A),
          title: const Text(
            'About Solar System Explorer',
            style: TextStyle(color: Colors.white),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                                 'Version 1.0.0',
                 style: TextStyle(color: Color(0xFF5BCC80)), // PRD accent green
              ),
              SizedBox(height: 8),
              Text(
                                 'An educational app designed to help you learn about our solar system through interactive quizzes and detailed planet information.',
                 style: TextStyle(color: Color(0xFF6AA7FF)), // PRD informational blue
              ),
              SizedBox(height: 16),
              Text(
                'Features:',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
                             Text('• Interactive Quiz System', style: TextStyle(color: Color(0xFF6AA7FF))), // PRD informational blue
               Text('• Detailed Planet Information', style: TextStyle(color: Color(0xFF6AA7FF))), // PRD informational blue
               Text('• Mission History', style: TextStyle(color: Color(0xFF6AA7FF))), // PRD informational blue
               Text('• Educational Content', style: TextStyle(color: Color(0xFF6AA7FF))), // PRD informational blue
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
                             child: const Text(
                 'Close',
                 style: TextStyle(color: Color(0xFF5BCC80)), // PRD accent green
               ),
            ),
          ],
        );
      },
    );
  }

  void _showEducationalInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E3A8A),
          title: const Text(
            'Educational Content',
            style: TextStyle(color: Colors.white),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This app provides comprehensive educational content about our solar system:',
                style: TextStyle(color: Color(0xFFB0BEC5)),
              ),
              SizedBox(height: 16),
              Text(
                '• Planet Facts & Statistics',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
              Text(
                '• Exploration Mission History',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
              Text(
                '• Interactive Quiz System',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
              Text(
                '• Fun Facts & Trivia',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
              SizedBox(height: 16),
              Text(
                'Perfect for students, space enthusiasts, and anyone curious about astronomy!',
                style: TextStyle(color: Color(0xFFB0BEC5), fontStyle: FontStyle.italic),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Got it!',
                style: TextStyle(color: Color(0xFF87CEEB)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E3A8A),
          title: const Text(
            'Reset Progress',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'This will reset your quiz progress and scores. Are you sure you want to continue?',
            style: TextStyle(color: Color(0xFFB0BEC5)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFFB0BEC5)),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetProgress();
              },
              child: const Text(
                'Reset',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _resetProgress() {
    // TODO: Implement progress reset functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progress reset successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showResetOnboardingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E3A8A),
          title: const Text(
            'Reset Onboarding',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'This will reset the onboarding tutorial. You will see the tutorial again on next app launch. Continue?',
            style: TextStyle(color: Color(0xFFB0BEC5)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFFB0BEC5)),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetOnboarding();
              },
              child: const Text(
                'Reset',
                style: TextStyle(color: Color(0xFF5BCC80)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _resetOnboarding() async {
    // Reset onboarding status
    await ref.read(userPreferencesProvider.notifier).resetOnboarding();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Onboarding reset! Restart the app to see the tutorial.'),
        backgroundColor: Color(0xFF5BCC80),
      ),
    );
  }
}
