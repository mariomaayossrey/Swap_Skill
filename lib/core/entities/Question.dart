class Question {
  final String id;
  final String question;
  final List<String> options;
  final int? correctIndex;
  final String level;

  Question({
    required this.id,
    required this.question,
    required this.options,
    this.correctIndex,
    required this.level,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    int? parseCorrectIndex(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    return Question(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      correctIndex: parseCorrectIndex(
        json['correct_index'] ?? json['correctIndex'],
      ),
      level: json['level']?.toString() ?? 'beginner',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'options': options,
    'correct_index': correctIndex,
    'level': level,
  };
}