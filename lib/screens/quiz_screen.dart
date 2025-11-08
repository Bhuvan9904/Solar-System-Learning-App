
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'quiz_results_screen.dart';
import 'dart:convert';
import 'dart:math';

class QuizScreen extends StatefulWidget {
  final Function(int)? onTabChange;
  
  const QuizScreen({super.key, this.onTabChange});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int currentQuestionIndex = 0;
  int score = 0;
  bool quizCompleted = false;
  bool showingFeedback = false;
  bool isCorrect = false;
  String selectedAnswer = '';
  List<Map<String, dynamic>> questions = [];
  bool isLoading = true;
  
  // Animation controllers
  late AnimationController _questionController;
  late AnimationController _answerController;
  late AnimationController _celebrationController;
  late AnimationController _progressController;
  
  // Animations
  late Animation<double> _answerScaleAnimation;
  late Animation<double> _celebrationScaleAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadQuizQuestions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preload award image used on results screen to avoid flicker or missing image on first build
    precacheImage(const AssetImage('assets/images/award_2405253.png'), context);
  }

  void _initializeAnimations() {
    // Question slide animation
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );


    // Answer scale animation
    _answerController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _answerScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _answerController,
      curve: Curves.easeInOut,
    ));

    // Celebration animation
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _celebrationScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    ));

    // Progress animation
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
    
    // Start progress animation
    _progressController.forward();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _celebrationController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _loadQuizQuestions() async {
    try {
      // Load questions from JSON file
      final String jsonString = await rootBundle.loadString('assets/data/quiz_questions.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> allQuestionsData = jsonData['quiz_questions'];
      
      // Convert to our format and filter by difficulty
      List<Map<String, dynamic>> allQuestions = [];
      
      for (var questionData in allQuestionsData) {
        Map<String, dynamic> question = {};
        
        // Convert different question types to our unified format
        switch (questionData['type']) {
          case 'multiple_choice':
            question = {
              'id': questionData['id'],
              'type': 'mc',
              'prompt': questionData['prompt'],
              'options': questionData['options'],
              'answer': questionData['correct'],
              'difficulty': questionData['difficulty'],
              'explanation': questionData['explanation'],
            };
            break;
          case 'true_false':
            question = {
              'id': questionData['id'],
              'type': 'tf',
              'prompt': questionData['prompt'],
              'answer': questionData['answer'],
              'difficulty': questionData['difficulty'],
              'explanation': questionData['explanation'],
            };
            break;
          case 'identify_planet':
            // Convert identify_planet to multiple choice
            List<String> options = List<String>.from(questionData['distractors']);
            options.add(questionData['correct']);
            options.shuffle();
            
            question = {
              'id': questionData['id'],
              'type': 'mc',
              'prompt': questionData['prompt'],
              'options': options,
              'answer': questionData['correct'],
              'difficulty': questionData['difficulty'],
              'explanation': questionData['explanation'],
            };
            break;
          case 'numeric_compare':
            // Convert numeric_compare to multiple choice
            final comparison = questionData['comparison'];
            final correct = questionData['correct'];
            List<String> options = [];
            
            if (comparison != null) {
              options = comparison.keys.toList();
              options.shuffle();
            }
            
            question = {
              'id': questionData['id'],
              'type': 'mc',
              'prompt': questionData['prompt'],
              'options': options,
              'answer': correct,
              'difficulty': questionData['difficulty'],
              'explanation': questionData['explanation'],
            };
            break;
        }
        
        if (question.isNotEmpty) {
          allQuestions.add(question);
        }
      }
      
      // Create a balanced quiz with random questions
      questions = _createBalancedQuiz(allQuestions);
      
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      
    } catch (e) {
      // Fallback to hardcoded questions if JSON loading fails
      print('Error loading quiz questions: $e');
      _loadFallbackQuestions();
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  
  void _loadFallbackQuestions() {
    List<Map<String, dynamic>> fallbackQuestions = [
      {"id":"q01","type":"mc","prompt":"Which planet has the Great Red Spot?","options":["Jupiter","Saturn","Neptune","Mars"],"answer":"Jupiter"},
      {"id":"q02","type":"tf","prompt":"Venus rotates retrograde.","answer":true},
      {"id":"q03","type":"mc","prompt":"Which planet is known as the Red Planet?","options":["Mars","Mercury","Venus","Pluto"],"answer":"Mars"},
      {"id":"q04","type":"mc","prompt":"Which planet has the most prominent ring system?","options":["Saturn","Jupiter","Uranus","Neptune"],"answer":"Saturn"},
      {"id":"q05","type":"mc","prompt":"Which planet is closest to the Sun?","options":["Mercury","Venus","Earth","Mars"],"answer":"Mercury"},
    ];
    questions = _shuffleQuestions(fallbackQuestions);
  }
  
  List<Map<String, dynamic>> _createBalancedQuiz(List<Map<String, dynamic>> allQuestions) {
    // Create a balanced quiz with 10 questions
    final int quizSize = 10;
    final Random random = Random();
    
    // Separate questions by difficulty
    final easyQuestions = allQuestions.where((q) => q['difficulty'] == 'easy').toList();
    final mediumQuestions = allQuestions.where((q) => q['difficulty'] == 'medium').toList();
    final hardQuestions = allQuestions.where((q) => q['difficulty'] == 'hard').toList();
    
    // Create balanced distribution: 4 easy, 4 medium, 2 hard
    List<Map<String, dynamic>> selectedQuestions = [];
    
    // Add easy questions
    if (easyQuestions.isNotEmpty) {
      easyQuestions.shuffle(random);
      selectedQuestions.addAll(easyQuestions.take(4));
    }
    
    // Add medium questions
    if (mediumQuestions.isNotEmpty) {
      mediumQuestions.shuffle(random);
      selectedQuestions.addAll(mediumQuestions.take(4));
    }
    
    // Add hard questions
    if (hardQuestions.isNotEmpty) {
      hardQuestions.shuffle(random);
      selectedQuestions.addAll(hardQuestions.take(2));
    }
    
    // If we don't have enough questions, fill with random ones
    if (selectedQuestions.length < quizSize) {
      final remainingQuestions = allQuestions.where((q) => !selectedQuestions.contains(q)).toList();
      remainingQuestions.shuffle(random);
      selectedQuestions.addAll(remainingQuestions.take(quizSize - selectedQuestions.length));
    }
    
    // Final shuffle and limit to quiz size
    selectedQuestions.shuffle(random);
    return selectedQuestions.take(quizSize).toList();
  }
  
  List<Map<String, dynamic>> _shuffleQuestions(List<Map<String, dynamic>> allQuestions) {
    // Create a copy of the questions list
    List<Map<String, dynamic>> shuffledQuestions = List.from(allQuestions);
    
    // Shuffle the questions
    shuffledQuestions.shuffle();
    
    // For multiple choice questions, also shuffle the options
    for (var question in shuffledQuestions) {
      if (question['type'] == 'mc' && question['options'] != null) {
        List<String> options = List<String>.from(question['options']);
        
        // Shuffle the options
        options.shuffle();
        
        // Update the question with shuffled options
        question['options'] = options;
        // Note: We don't need to update the answer since we're comparing the string value
      }
    }
    
    return shuffledQuestions;
  }

  void _answerQuestion(dynamic answer) {
    if (showingFeedback) return; // Prevent multiple taps
    
    final currentQuestion = questions[currentQuestionIndex];
    bool correct = false;

    switch (currentQuestion['type']) {
      case 'mc':
        correct = answer.toString().toLowerCase() == currentQuestion['answer'].toString().toLowerCase();
        break;
      case 'tf':
        correct = answer == currentQuestion['answer'];
        break;
    }

    setState(() {
      showingFeedback = true;
      isCorrect = correct;
      selectedAnswer = answer.toString();
    });

    if (correct) {
      score++;
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  void _moveToNextQuestion() {
    _questionController.forward().then((_) {
      setState(() {
        showingFeedback = false;
        if (currentQuestionIndex < questions.length - 1) {
          currentQuestionIndex++;
        } else {
          quizCompleted = true;
          final int totalQuestions = questions.length;
          final int finalScore = score;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QuizResultsScreen(
                  score: finalScore,
                  total: totalQuestions,
                  onTryAgain: _restartQuiz,
                  onBackToHome: () {
                    setState(() {
                      currentQuestionIndex = 0;
                      score = 0;
                      quizCompleted = false;
                    });
                    widget.onTabChange?.call(0);
                  },
                ),
              ),
            );
          });
        }
      });
      
      _questionController.reset();
      _answerController.reset();
      _celebrationController.reset();
    });
  }

  void _restartQuiz() {
    setState(() {
      currentQuestionIndex = 0;
      score = 0;
      quizCompleted = false;
      showingFeedback = false;
      isLoading = true;
    });
    
    // Reload and randomize questions for a fresh quiz experience
    _loadQuizQuestions().then((_) {
      if (mounted) {
        _progressController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
            colors: [
              Color(0xFF0B0E12),
              Color(0xFF12161D),
            ],
          ),
        ),
        child: isLoading ? _buildLoadingScreen() : _buildQuestionScreen(),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF5BCC80).withOpacity(0.2),
                  const Color(0xFF6AA7FF).withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: const Color(0xFF5BCC80),
                width: 2,
              ),
            ),
            child: const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5BCC80)),
              strokeWidth: 4,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Loading Quiz Questions...',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Preparing your personalized quiz',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionScreen() {
    final currentQuestion = questions[currentQuestionIndex];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress bar
          _buildProgressBar(),
          
          const SizedBox(height: 24),
          
          // Question card
          _buildQuestionCard(currentQuestion),
          
          const SizedBox(height: 24),
          
          // Answer options
          _buildAnswerOptions(currentQuestion),
          
          const SizedBox(height: 16),
          
          // Feedback indicator
          if (showingFeedback) _buildFeedbackIndicator(),
          
          const SizedBox(height: 16),
          
          // Navigation buttons
          if (showingFeedback) _buildNavigationButtons(),
          
          // Add bottom padding for better scrolling
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (currentQuestionIndex + 1) / questions.length;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF12161D).withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF5BCC80).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${currentQuestionIndex + 1} of ${questions.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6AA7FF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFF6AA7FF),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5BCC80)),
                minHeight: 8,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question) {
    return Container(
      width: double.infinity,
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
          color: const Color(0xFF5BCC80).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Question icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF5BCC80).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.quiz,
              color: const Color(0xFF5BCC80),
              size: 24,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            question['prompt'],
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(Map<String, dynamic> question) {
    switch (question['type']) {
      case 'mc':
        final options = question['options'] as List;
        // For 3 options, use a special layout with 2 on top and 1 centered below
        if (options.length == 3) {
          return Column(
            children: [
              // First row with 2 options
              Row(
                children: [
                  Expanded(
                    child: _buildAnswerButton(options[0], () => _answerQuestion(options[0])),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildAnswerButton(options[1], () => _answerQuestion(options[1])),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Second row with 1 centered option
              SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    const Spacer(),
                    Expanded(
                      flex: 2,
                      child: _buildAnswerButton(options[2], () => _answerQuestion(options[2])),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ],
          );
        }
        
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: options.length,
          itemBuilder: (context, index) {
            return _buildAnswerButton(options[index], () => _answerQuestion(options[index]));
          },
        );
      
      case 'tf':
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: [
            _buildAnswerButton('True', () => _answerQuestion(true)),
            _buildAnswerButton('False', () => _answerQuestion(false)),
          ],
        );
      
      default:
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B6B).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFFF6B6B),
              width: 1,
            ),
          ),
          child: const Text(
            'Question type not supported',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        );
    }
  }

  Widget _buildAnswerButton(String text, VoidCallback onPressed) {
    final isSelected = selectedAnswer == text;
    
    // Handle both string and boolean comparisons for correct answer detection
    final correctAnswer = questions[currentQuestionIndex]['answer'];
    bool isCorrectAnswer = false;
    
    if (correctAnswer is bool) {
      // For true/false questions, compare boolean values
      isCorrectAnswer = (text == 'True' && correctAnswer == true) || 
                       (text == 'False' && correctAnswer == false);
    } else {
      // For multiple choice questions, compare string values (case-insensitive)
      isCorrectAnswer = correctAnswer.toString().toLowerCase() == text.toLowerCase();
    }
    
    Color buttonColor = const Color(0xFF12161D);
    Color borderColor = Colors.grey.withOpacity(0.3);
    Color textColor = Colors.white;
    
    if (showingFeedback) {
      if (isSelected && isCorrect) {
        buttonColor = const Color(0xFF5BCC80);
        borderColor = const Color(0xFF5BCC80);
      } else if (isSelected && !isCorrect) {
        buttonColor = const Color(0xFFFF6B6B);
        borderColor = const Color(0xFFFF6B6B);
      } else if (isCorrectAnswer) {
        buttonColor = const Color(0xFF5BCC80).withOpacity(0.2);
        borderColor = const Color(0xFF5BCC80);
      }
    }
    
    return AnimatedBuilder(
      animation: _answerScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isSelected ? _answerScaleAnimation.value : 1.0,
          child: Container(
            height: 60,
            child: ElevatedButton(
              onPressed: showingFeedback ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: textColor,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor, width: 2),
                ),
                elevation: showingFeedback ? 0 : 4,
                shadowColor: Colors.black.withOpacity(0.3),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showingFeedback && isSelected) ...[
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(height: 4),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeedbackIndicator() {
    final currentQuestion = questions[currentQuestionIndex];
    final explanation = currentQuestion['explanation'] ?? '';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect 
          ? const Color(0xFF5BCC80).withOpacity(0.1)
          : const Color(0xFFFF6B6B).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect ? const Color(0xFF5BCC80) : const Color(0xFFFF6B6B),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? const Color(0xFF5BCC80) : const Color(0xFFFF6B6B),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Correct!' : 'Incorrect',
                style: TextStyle(
                  color: isCorrect ? const Color(0xFF5BCC80) : const Color(0xFFFF6B6B),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                explanation,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                _moveToNextQuestion();
              },
              icon: Icon(
                currentQuestionIndex < questions.length - 1 
                  ? Icons.arrow_forward 
                  : Icons.emoji_events,
                size: 20,
              ),
              label: Text(
                currentQuestionIndex < questions.length - 1 
                  ? 'Next Question' 
                  : 'See Results',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6AA7FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    final percentage = (score / questions.length * 100).round();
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

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Celebration animation
            AnimatedBuilder(
              animation: _celebrationScaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _celebrationScaleAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.all(32),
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
                      border: Border.all(
                        color: badgeColor,
                        width: 3,
                      ),
                    ),
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white, // High-contrast background for visibility
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/award_2405253.png',
                        width: 84,
                        height: 84,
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
                );
              },
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Quiz Complete!',
              style: const TextStyle(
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
                border: Border.all(
                  color: const Color(0xFF5BCC80),
                  width: 2,
                ),
              ),
              child: Text(
                '$score / ${questions.length}',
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
                color: badgeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: badgeColor,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    badge,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _restartQuiz();
                      HapticFeedback.lightImpact();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5BCC80),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: const Text(
                      'Try Again',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        currentQuestionIndex = 0;
                        score = 0;
                        quizCompleted = false;
                      });
                      widget.onTabChange?.call(0);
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
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
