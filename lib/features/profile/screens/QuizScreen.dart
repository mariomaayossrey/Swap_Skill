import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math';
import '../../../core/entities/Question.dart';
import '../../../core/localization/app_localizations.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String skillName;
  final String? sessionId;

  const QuizScreen({
    required this.questions,
    required this.skillName,
    this.sessionId,
    super.key,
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
  List<bool> _manualAnswers = [];

  @override
  void initState() {
    super.initState();
    questions = widget.questions;

    _initializeQuestionOrder();

    userAnswers = List<bool?>.filled(questions.length, null);
    _manualAnswers = List<bool>.filled(questions.length, false);

    _startTimer();
  }

  void _initializeQuestionOrder() {
    int seed = widget.sessionId?.hashCode ?? DateTime.now().millisecondsSinceEpoch;
    _random = Random(seed);

    _questionOrder = List<int>.generate(questions.length, (index) => index);

    _shuffleList(_questionOrder);

    questions = _questionOrder.map((index) => widget.questions[index]).toList();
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
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
      _manualAnswers[current] = false;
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

  void answer(int index) {
    if (_isAnswered) return;

    _isAnswered = true;
    _selectedOptionIndex = index;
    _manualAnswers[current] = true;
    _timer?.cancel();

    final currentQuestion = questions[current];

    if (currentQuestion.correctIndex == null) {
      userAnswers[current] = null;
    } else {
      userAnswers[current] = index == currentQuestion.correctIndex;
      if (userAnswers[current] == true) {
        score++;
      }
    }

    setState(() {});

    Future.delayed(const Duration(seconds: 1), () {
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
    int totalQuestions = questions.length;

    for (int i = 0; i < totalQuestions; i++) {
      if (userAnswers[i] == true) {
        correctAnswers++;
      } else if (userAnswers[i] == false) {
        if (_manualAnswers[i] == true) {
          wrongAnswers++;
        } else {
          timeOutAnswers++;
        }
      }
    }

    double percentage = ((correctAnswers / totalQuestions) * 100);
    String performanceText = _getPerformanceText(percentage);
    Color performanceColor = _getPerformanceColor(percentage);
    IconData performanceIcon = _getPerformanceIcon(percentage);
    final loc = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          elevation: 10,
          child: SingleChildScrollView(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                performanceColor.withOpacity(0.8),
                                performanceColor.withOpacity(0.4),
                              ],
                            ),
                            shape: BoxShape.circle,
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
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(performanceIcon, size: 32, color: Colors.white),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${percentage.toStringAsFixed(0)}%",
                                    style: const TextStyle(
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
                        const SizedBox(height: 20),
                        Text(
                          loc.translate('quiz_completed'),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[900],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.skillName,
                          style: TextStyle(
                            fontSize: 18,
                            color: performanceColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: performanceColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            loc.translate(performanceText),
                            style: TextStyle(
                              fontSize: 16,
                              color: performanceColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildScoreCard(
                          title: loc.translate('correct'),
                          value: correctAnswers,
                          total: totalQuestions,
                          color: Colors.green,
                          icon: Icons.check_circle,
                        ),
                        _buildScoreCard(
                          title: loc.translate('wrong'),
                          value: wrongAnswers,
                          total: totalQuestions,
                          color: Colors.red,
                          icon: Icons.cancel,
                        ),
                        _buildScoreCard(
                          title: loc.translate('time_out'),
                          value: timeOutAnswers,
                          total: totalQuestions,
                          color: Colors.orange,
                          icon: Icons.timer_off,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translate('performance_insights'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInsightItem(
                        title: loc.translate('speed'),
                        subtitle: timeOutAnswers == 0
                            ? loc.translate('good_timing')
                            : loc.translate('too_many_timeouts'),
                        icon: Icons.flash_on,
                        color: timeOutAnswers == 0 ? Colors.green : Colors.orange,
                      ),
                      _buildInsightItem(
                        title: loc.translate('accuracy'),
                        subtitle: percentage >= 70
                            ? loc.translate('high')
                            : percentage >= 50
                            ? loc.translate('average')
                            : loc.translate('low'),
                        icon: Icons.bar_chart,
                        color: percentage >= 70
                            ? Colors.green
                            : percentage >= 50
                            ? Colors.amber
                            : Colors.red,
                      ),
                      _buildInsightItem(
                        title: loc.translate('consistency'),
                        subtitle: timeOutAnswers == 0
                            ? loc.translate('consistent')
                            : loc.translate('inconsistent_timing'),
                        icon: Icons.trending_up,
                        color: timeOutAnswers == 0 ? Colors.green : Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context, percentage);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: performanceColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Center(
                      child: Text(
                        loc.translate('finish_quiz'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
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

  Widget _buildInsightItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 12),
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

  IconData _getPerformanceIcon(double percentage) {
    if (percentage >= 90) return Icons.emoji_events;
    if (percentage >= 80) return Icons.star;
    if (percentage >= 70) return Icons.thumb_up;
    if (percentage >= 60) return Icons.school;
    if (percentage >= 50) return Icons.auto_stories;
    return Icons.psychology;
  }

  String _getPerformanceText(double percentage) {
    if (percentage >= 90) return 'excellent';
    if (percentage >= 80) return 'great_job';
    if (percentage >= 70) return 'good_work';
    if (percentage >= 60) return 'not_bad';
    if (percentage >= 50) return 'keep_practicing';
    return 'needs_improvement';
  }

  Color _getPerformanceColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.blue;
    if (percentage >= 60) return Colors.orange;
    if (percentage >= 50) return Colors.amber;
    return Colors.red;
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final q = questions[current];

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.skillName} ${loc.translate('quiz')}"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${loc.translate('question')} ${current + 1}/${questions.length}",
                  style: const TextStyle(fontSize: 14),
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
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${loc.translate('progress')}: ${current + 1}/${questions.length}",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _secondsRemaining <= 5
                            ? Colors.red.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _secondsRemaining <= 5 ? Colors.red : Colors.blue,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.timer,
                            size: 16,
                            color: _secondsRemaining <= 5 ? Colors.red : Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(_secondsRemaining),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _secondsRemaining <= 5 ? Colors.red : Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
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
                          "${loc.translate('question')} ${current + 1} ${loc.translate('of')} ${questions.length}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        if (q.level != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: q.level == "Easy"
                                  ? Colors.green.withOpacity(0.1)
                                  : q.level == "Medium"
                                  ? Colors.orange.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: q.level == "Easy"
                                    ? Colors.green
                                    : q.level == "Medium"
                                    ? Colors.orange
                                    : Colors.red,
                              ),
                            ),
                            child: Text(
                              loc.translate(q.level!.toLowerCase()),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: q.level == "Easy"
                                    ? Colors.green
                                    : q.level == "Medium"
                                    ? Colors.orange
                                    : Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      q.question,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (q.correctIndex == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          loc.translate('correct_answer_not_specified'),
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: q.options.length,
                itemBuilder: (context, index) {
                  Color borderColor = Colors.transparent;
                  double borderWidth = 1.0;

                  if (_isAnswered) {
                    if (index == q.correctIndex) {
                      borderColor = Colors.green;
                      borderWidth = 2.0;
                    } else if (index == _selectedOptionIndex && index != q.correctIndex) {
                      borderColor = Colors.red;
                      borderWidth = 2.0;
                    }
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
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
                          String.fromCharCode(65 + index),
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