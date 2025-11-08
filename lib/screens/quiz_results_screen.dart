import 'package:flutter/material.dart';

class QuizResultsScreen extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onTryAgain;
  final VoidCallback onBackToHome;

  const QuizResultsScreen({
    super.key,
    required this.score,
    required this.total,
    required this.onTryAgain,
    required this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    final int percentage = (score / total * 100).round();

    String badge = '';
    String message = '';
    Color badgeColor = const Color(0xFF5BCC80);

    if (percentage >= 90) {
      badge = '🌟 Solar System Master';
      message = 'Outstanding! You\'re a true space expert!';
    } else if (percentage >= 80) {
      badge = '🚀 Space Explorer';
      message = 'Excellent! You know your planets well!';
    } else if (percentage >= 70) {
      badge = '🌍 Planet Enthusiast';
      message = 'Great job! Keep exploring the cosmos!';
    } else if (percentage >= 60) {
      badge = '⭐ Stargazer';
      message = 'Good effort! The universe awaits!';
    } else {
      badge = '🌱 Space Beginner';
      message = 'Keep learning! Every expert was once a beginner!';
      badgeColor = const Color(0xFF6AA7FF);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFF12161D),
        foregroundColor: Colors.white,
        title: const Text('Planet Quiz'),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0E12), Color(0xFF12161D)],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        badgeColor.withOpacity(0.2),
                        badgeColor.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: badgeColor, width: 3),
                  ),
                  child: Container(
                    width: 148,
                    height: 148,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/award_2405253.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.emoji_events,
                          size: 80,
                          color: badgeColor,
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                const Text(
                  'Quiz Complete!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5BCC80).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: const Color(0xFF5BCC80), width: 2),
                  ),
                  child: Text(
                    '$score / $total',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5BCC80),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '$percentage% accuracy',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xFF6AA7FF),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12161D),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: badgeColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.star, color: Color(0xFFFFD700)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              badge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              message,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onTryAgain();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5BCC80),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Try Again',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onBackToHome();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF5BCC80),
                          side: const BorderSide(color: Color(0xFF5BCC80), width: 2),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Back to Home',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


