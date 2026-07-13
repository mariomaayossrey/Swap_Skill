import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math';
import '../../../core/entities/Question.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/colors.dart';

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

  List<int?> userSelectedIndices = [];
  List<bool?> userAnswers = [];
  List<bool> _manualAnswers = [];

  Timer? _timer;
  int _secondsRemaining = 10;
  bool _isAnswered = false;
  bool _isReviewMode = false;

  Random _random = Random();
  List<int> _questionOrder = [];
  int? _selectedOptionIndex;

  @override
  void initState() {
    super.initState();
    questions = widget.questions;
    _initializeQuestionOrder();

    userAnswers = List<bool?>.filled(questions.length, null);
    userSelectedIndices = List<int?>.filled(questions.length, null);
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
      userSelectedIndices[current] = -1;
      _manualAnswers[current] = false;
      userAnswers[current] = false;
      _nextQuestion();
    }
  }

  void answer(int index) {
    if (_isAnswered || _isReviewMode) return;

    _isAnswered = true;
    _selectedOptionIndex = index;
    userSelectedIndices[current] = index;
    _manualAnswers[current] = true;
    _timer?.cancel();

    final currentQuestion = questions[current];
    if (currentQuestion.correctIndex != null) {
      userAnswers[current] = index == currentQuestion.correctIndex;
      if (userAnswers[current] == true) {
        score++;
      }
    }

    setState(() {});

    Future.delayed(const Duration(milliseconds: 800), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (current < questions.length - 1) {
      setState(() {
        current++;
        _startTimer();
      });
    } else {
      _showResults();
    }
  }

  void _enterReviewMode() {
    Navigator.pop(context);
    setState(() {
      _isReviewMode = true;
    });
  }

  void _showResults() {
    _timer?.cancel();
    int correctAnswers = userAnswers.where((e) => e == true).length;
    double percentage = ((correctAnswers / questions.length) * 100);
    final loc = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(child: Text(loc.translate('quiz_completed'))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("${percentage.toStringAsFixed(0)}%",
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: _getPerformanceColor(percentage))),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _enterReviewMode,
              icon: const Icon(Icons.fact_check),
              label: Text(loc.translate('review_answers')), // مترجم
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, percentage);
              },
              child: Text(loc.translate('finish_quiz')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    if (_isReviewMode) return _buildReviewBody(loc);

    final q = questions[current];
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.skillName} ${loc.translate('quiz')}"),
        elevation: 0,
      ),
      body: _buildQuizBody(loc, q),
    );
  }

  Widget _buildQuizBody(AppLocalizations loc, Question q) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: (current + 1) / questions.length,
            backgroundColor: Colors.grey[200],
            color: AppColors.primaryColor,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${loc.translate('question')} ${current + 1}/${questions.length}"),
              _buildTimerBadge(),
            ],
          ),
          const SizedBox(height: 20),
          _buildQuestionCard(q),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: q.options.length,
              itemBuilder: (context, index) => _buildOptionItem(q, index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewBody(AppLocalizations loc) {
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('review_answers')), // مترجم
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, (score / questions.length) * 100),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final q = questions[index];
          final userChoice = userSelectedIndices[index];
          final isCorrect = userAnswers[index] == true;

          return Card(
            margin: const EdgeInsets.only(bottom: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect ? Colors.green : Colors.red),
                      const SizedBox(width: 8),
                      Text("${loc.translate('question')} ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(q.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 15),
                  ...List.generate(q.options.length, (optIndex) {
                    bool isThisCorrect = q.correctIndex == optIndex;
                    bool isThisUserChoice = userChoice == optIndex;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isThisCorrect
                            ? Colors.green.withOpacity(0.1)
                            : (isThisUserChoice ? Colors.red.withOpacity(0.1) : Colors.grey[50]),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isThisCorrect ? Colors.green : (isThisUserChoice ? Colors.red : Colors.transparent),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text("${String.fromCharCode(65 + optIndex)}: ", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(child: Text(q.options[optIndex])),
                          if (isThisCorrect) const Icon(Icons.check, size: 16, color: Colors.green),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimerBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _secondsRemaining <= 3 ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text("00:${_secondsRemaining.toString().padLeft(2, '0')}",
          style: TextStyle(fontWeight: FontWeight.bold, color: _secondsRemaining <= 3 ? Colors.red : Colors.blue)),
    );
  }

  Widget _buildQuestionCard(Question q) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(q.question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildOptionItem(Question q, int index) {
    bool isCorrect = _isAnswered && index == q.correctIndex;
    bool isWrong = _isAnswered && _selectedOptionIndex == index && index != q.correctIndex;

    return GestureDetector(
      onTap: () => answer(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCorrect ? Colors.green.withOpacity(0.1) : (isWrong ? Colors.red.withOpacity(0.1) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCorrect ? Colors.green : (isWrong ? Colors.red : Colors.grey.shade300),
            width: (isCorrect || isWrong) ? 2 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: isCorrect ? Colors.green : (isWrong ? Colors.red : AppColors.primaryColor.withOpacity(0.1)),
              child: Text(String.fromCharCode(65 + index),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: (isCorrect || isWrong) ? Colors.white : AppColors.primaryColor)),
            ),
            const SizedBox(width: 15),
            Expanded(child: Text(q.options[index], style: const TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }

  Color _getPerformanceColor(double p) => p >= 70 ? Colors.green : (p >= 50 ? Colors.orange : Colors.red);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}