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
    int seed = widget.sessionId?.hashCode ?? DateTime.now().millisecondsSinceEpoch;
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

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        // انتهى الوقت
        timer.cancel();
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    if (!_isAnswered && current < questions.length) {
      // إذا انتهى الوقت ولم يتم الإجابة، تحسب الإجابة خاطئة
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
    int totalQuestions = questions.length;
    int timeOutQuestions = 0;

    for (int i = 0; i < userAnswers.length; i++) {
      if (userAnswers[i] == true) correctAnswers++;
      if (userAnswers[i] == false && !_isAnsweredForQuestion(i)) timeOutQuestions++;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Quiz Completed!"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Skill: ${widget.skillName}", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Text("Total Questions: $totalQuestions"),
              Text("Correct Answers: $correctAnswers"),
              Text("Time Out Answers: $timeOutQuestions"),
              Text("Score: ${((correctAnswers / totalQuestions) * 100).toStringAsFixed(1)}%"),
              SizedBox(height: 10),
              if (timeOutQuestions > 0)
                Text(
                  "Note: $timeOutQuestions question(s) were marked as wrong due to timeout.",
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                  ),
                ),
              SizedBox(height: 5),
              if (correctAnswers < totalQuestions - timeOutQuestions)
                Text(
                  "Note: Some questions may not have correct answers marked in the system.",
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, (correctAnswers / totalQuestions) * 100);
            },
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  bool _isAnsweredForQuestion(int index) {
    return userAnswers[index] != false || index == current;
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
            // شريط التقدم والوقت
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
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _secondsRemaining <= 5 ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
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
                          SizedBox(width: 4),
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
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: q.level == "Easy" ? Colors.green.withOpacity(0.1) :
                              q.level == "Medium" ? Colors.orange.withOpacity(0.1) :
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
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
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