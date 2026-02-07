import 'dart:async';

import 'package:flutter/material.dart';
import 'dart:math';
import '../../../core/entities/Question.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String skillName;
  final String? sessionId;

  const QuizScreen({
    required this.questions,
    required this.skillName,
    this.sessionId,
    super.key
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<Question> questions;
  int current = 0;
  int score = 0;
  List<bool?> userAnswers = [];
  Timer? _timer;
  int _secondsRemaining = 10;
  bool _isAnswered = false;
  Random _random = Random();
  List<int> _questionOrder = [];
  int? _selectedOptionIndex;

  @override
  void initState() {
    super.initState();
    questions = widget.questions;

    _initializeQuestionOrder();

    userAnswers = List<bool?>.filled(questions.length, null);

    _startTimer();

    _debugQuestions();
  }

  void _initializeQuestionOrder() {
    int seed = widget.sessionId?.hashCode ?? DateTime
        .now()
        .millisecondsSinceEpoch;
    _random = Random(seed);

    _questionOrder = List<int>.generate(questions.length, (index) => index);

    _shuffleList(_questionOrder);

    questions = _questionOrder.map((index) => widget.questions[index]).toList();

    print('🔄 Question order initialized with seed: $seed');
    print('🔀 Question order: $_questionOrder');
  }

  void _shuffleList(List<int> list) {
    for (int i = list.length - 1; i > 0; i--) {
      int j = _random.nextInt(i + 1);
      int temp = list[i];
      list[i] = list[j];
      list[j] = temp;
    }
  }

  void _startTimer() {
    _secondsRemaining = 10;
    _isAnswered = false;
    _selectedOptionIndex = null;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    if (!_isAnswered && current < questions.length) {
      userAnswers[current] = false;

      if (current < questions.length - 1) {
        setState(() {
          current++;
          _startTimer();
        });
      } else {
        _showResults();
      }
    }
  }

  void _debugQuestions() {
    print('🔍 === DEBUG QUESTIONS ===');
    print('Total questions: ${questions.length}');
    print('Skill: ${widget.skillName}');
    print('Session ID: ${widget.sessionId}');
    print('Question order: $_questionOrder');

    for (int i = 0; i < questions.length; i++) {
      final q = questions[i];
      final originalIndex = _questionOrder[i];

      print('\nQuestion ${i + 1} (Original: ${originalIndex + 1}):');
      print('  ID: ${q.id}');
      print('  Question: ${q.question}');
      print('  Options: ${q.options}');
      print('  Correct Index: ${q.correctIndex}');
      print('  Level: ${q.level}');
    }
  }

  void answer(int index) {
    if (_isAnswered) return;

    _isAnswered = true;
    _selectedOptionIndex = index;
    _timer?.cancel();

    final currentQuestion = questions[current];

    if (currentQuestion.correctIndex == null) {
      print('⚠️ Warning: correctIndex is null for question ${current + 1}');
      userAnswers[current] = null;
    } else {
      userAnswers[current] = index == currentQuestion.correctIndex;
      if (userAnswers[current] == true) {
        score++;
      }
    }

    setState(() {});

    Future.delayed(Duration(seconds: 1), () {
      if (current < questions.length - 1) {
        setState(() {
          current++;
          _startTimer();
        });
      } else {
        _showResults();
      }
    });
  }

  void _showResults() {
    _timer?.cancel();

    int correctAnswers = 0;
    int wrongAnswers = 0;
    int timeOutAnswers = 0;
    int notAnswered = 0;
    int totalQuestions = questions.length;

    // Calculate statistics
    for (int i = 0; i < userAnswers.length; i++) {
      if (userAnswers[i] == true) {
        correctAnswers++;
      } else if (userAnswers[i] == false) {
        wrongAnswers++;
      } else {
        notAnswered++;
      }
    }

    // Count timeout questions
    for (int i = 0; i < current; i++) {
      if (userAnswers[i] == false && !_isAnsweredForQuestion(i)) {
        timeOutAnswers++;
      }
    }

    double percentage = ((correctAnswers / totalQuestions) * 100);
    String performanceText = _getPerformanceText(percentage);
    Color performanceColor = _getPerformanceColor(percentage);
    IconData performanceIcon = _getPerformanceIcon(percentage);

    // Show the enhanced results dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) {
        // Trigger a little animation after dialog appears
        Future.delayed(Duration(milliseconds: 300), () {
          // You could trigger confetti or other animations here
        });

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          elevation: 10,
          child: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(maxWidth: 500),
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with animated elements
                  Center(
                    child: Column(
                      children: [
                        // Animated score circle
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                performanceColor.withOpacity(0.8),
                                performanceColor.withOpacity(0.4),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: performanceColor.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: percentage / 100,
                                  strokeWidth: 8,
                                  backgroundColor: performanceColor.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    performanceIcon,
                                    size: 32,
                                    color: Colors.white,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "${percentage.toStringAsFixed(0)}%",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 20),

                        // Result title with animation
                        Column(
                          children: [
                            Text(
                              "Quiz Completed!",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              widget.skillName,
                              style: TextStyle(
                                fontSize: 18,
                                color: performanceColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: performanceColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                performanceText,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: performanceColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32),

                  // Score Summary Cards
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildScoreCard(
                              title: "Correct",
                              value: correctAnswers,
                              total: totalQuestions,
                              color: Colors.green,
                              icon: Icons.check_circle,
                            ),
                            _buildScoreCard(
                              title: "Wrong",
                              value: wrongAnswers,
                              total: totalQuestions,
                              color: Colors.red,
                              icon: Icons.cancel,
                            ),
                            _buildScoreCard(
                              title: "Time Out",
                              value: timeOutAnswers,
                              total: totalQuestions,
                              color: Colors.orange,
                              icon: Icons.timer_off,
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: (correctAnswers / totalQuestions),
                          backgroundColor: Colors.grey[200],
                          color: performanceColor,
                          borderRadius: BorderRadius.circular(10),
                          minHeight: 12,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32),

                  // Detailed Statistics
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Detailed Statistics",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[900],
                        ),
                      ),
                      SizedBox(height: 16),

                      _buildStatRow(
                        label: "Accuracy",
                        value: "${percentage.toStringAsFixed(1)}%",
                        icon: Icons.bar_chart,
                        color: performanceColor,
                      ),
                      _buildStatRow(
                        label: "Time Per Question",
                        value: "10s",
                        icon: Icons.schedule,
                        color: Colors.blue,
                      ),
                      _buildStatRow(
                        label: "Completion",
                        value: "${((current + 1) / totalQuestions * 100).toStringAsFixed(0)}%",
                        icon: Icons.assignment_turned_in,
                        color: Colors.purple,
                      ),
                    ],
                  ),

                  SizedBox(height: 32),

                  // Performance Insights
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          performanceColor.withOpacity(0.05),
                          performanceColor.withOpacity(0.02),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: performanceColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.insights, color: performanceColor),
                            SizedBox(width: 8),
                            Text(
                              "Performance Insights",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildInsightItem(
                          title: "Speed",
                          subtitle: percentage >= 80 ? "Excellent" : percentage >= 60 ? "Good" : "Needs improvement",
                          icon: Icons.flash_on,
                          color: percentage >= 80 ? Colors.green : percentage >= 60 ? Colors.amber : Colors.red,
                        ),
                        _buildInsightItem(
                          title: "Accuracy",
                          subtitle: percentage >= 70 ? "High" : percentage >= 50 ? "Average" : "Low",
                          icon: Icons.bar_chart,
                          color: percentage >= 70 ? Colors.green : percentage >= 50 ? Colors.amber : Colors.red,
                        ),
                        _buildInsightItem(
                          title: "Consistency",
                          subtitle: timeOutAnswers == 0 ? "Consistent" : "Inconsistent timing",
                          icon: Icons.trending_up,
                          color: timeOutAnswers == 0 ? Colors.green : Colors.orange,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          child: Text(
                            "Review Answers",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context, percentage);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: performanceColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            shadowColor: performanceColor.withOpacity(0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Finish Quiz",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  // Retry option for low scores
                  if (percentage < 60)
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            current = 0;
                            score = 0;
                            userAnswers = List<bool?>.filled(questions.length, null);
                            _startTimer();
                          });
                        },
                        icon: Icon(Icons.refresh, size: 18),
                        label: Text(
                          "Try Again for Better Score",
                          style: TextStyle(color: performanceColor),
                        ),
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

// Helper methods for the enhanced dialog
  Widget _buildScoreCard({
    required String title,
    required int value,
    required int total,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        SizedBox(height: 8),
        Text(
          "$value",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String description,
    bool showDivider = false,
  }) {
    return Column(
      children: [
        if (showDivider)
          Divider(height: 24, color: Colors.grey[200]),
        SizedBox(height: showDivider ? 0 : 8),
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getPerformanceIcon(double percentage) {
    if (percentage >= 90) return Icons.emoji_events;
    if (percentage >= 80) return Icons.star;
    if (percentage >= 70) return Icons.thumb_up;
    if (percentage >= 60) return Icons.school;
    if (percentage >= 50) return Icons.auto_stories;
    return Icons.psychology;
  }

  String _getPerformanceText(double percentage) {
    if (percentage >= 90) return "Excellent! 🎉";
    if (percentage >= 80) return "Great Job! 👍";
    if (percentage >= 70) return "Good Work! 👏";
    if (percentage >= 60) return "Not Bad! 🤔";
    if (percentage >= 50) return "Keep Practicing! 📚";
    return "Needs Improvement 💪";
  }

  Color _getPerformanceColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.blue;
    if (percentage >= 60) return Colors.orange;
    if (percentage >= 50) return Colors.amber;
    return Colors.red;
  }

  bool _isAnsweredForQuestion(int index) {
    return userAnswers[index] != false || index == current;
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds
        .toString()
        .padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[current];

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.skillName} Quiz"),
        actions: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Question ${current + 1}/${questions.length}",
                  style: TextStyle(fontSize: 14),
                ),

              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                LinearProgressIndicator(
                  value: (current + 1) / questions.length,
                  backgroundColor: Colors.grey[200],
                  color: Colors.blue,
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Progress: ${current + 1}/${questions.length}",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _secondsRemaining <= 5 ? Colors.red.withOpacity(
                            0.1) : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _secondsRemaining <= 5 ? Colors.red : Colors
                              .blue,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.timer,
                            size: 16,
                            color: _secondsRemaining <= 5 ? Colors.red : Colors
                                .blue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            _formatTime(_secondsRemaining),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _secondsRemaining <= 5
                                  ? Colors.red
                                  : Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 20),

            // السؤال
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Question ${current + 1} of ${questions.length}",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        if (q.level != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8,
                                vertical: 2),
                            decoration: BoxDecoration(
                              color: q.level == "Easy" ? Colors.green
                                  .withOpacity(0.1) :
                              q.level == "Medium" ? Colors.orange.withOpacity(
                                  0.1) :
                              Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: q.level == "Easy" ? Colors.green :
                                q.level == "Medium" ? Colors.orange :
                                Colors.red,
                              ),
                            ),
                            child: Text(
                              q.level ?? "",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: q.level == "Easy" ? Colors.green :
                                q.level == "Medium" ? Colors.orange :
                                Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      q.question,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (q.correctIndex == null)
                      Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text(
                          "⚠️ Note: Correct answer not specified in system",
                          style: TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // الخيارات
            Expanded(
              child: ListView.builder(
                itemCount: q.options.length,
                itemBuilder: (context, index) {
                  // Determine the border color for each option
                  Color borderColor = Colors.transparent;
                  double borderWidth = 1.0;

                  if (_isAnswered) {
                    if (index == q.correctIndex) {
                      // Correct answer - green border
                      borderColor = Colors.green;
                      borderWidth = 2.0;
                    } else if (index == _selectedOptionIndex &&
                        index != q.correctIndex) {
                      // User selected wrong answer - red border
                      borderColor = Colors.red;
                      borderWidth = 2.0;
                    }
                  }

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(
                        color: borderColor,
                        width: borderWidth,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _isAnswered && index == q.correctIndex
                            ? Colors.green.withOpacity(0.2)
                            : Colors.blue.withOpacity(0.1),
                        child: Text(
                          String.fromCharCode(65 + index), // A, B, C, D
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isAnswered && index == q.correctIndex
                                ? Colors.green
                                : Colors.blue,
                          ),
                        ),
                      ),
                      title: Text(
                        q.options[index],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: _isAnswered && index == q.correctIndex
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      tileColor: _isAnswered && index == q.correctIndex
                          ? Colors.green.withOpacity(0.05)
                          : null,
                      onTap: () => answer(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}