class Question {
  final int id;
  final int categoryId;
  final String questionText;
  final List<String> options; // length 4: [A, B, C, D]
  final String correctOption; // 'A' | 'B' | 'C' | 'D'
  final String difficulty;

  const Question({
    required this.id,
    required this.categoryId,
    required this.questionText,
    required this.options,
    required this.correctOption,
    required this.difficulty,
  });

  // Index into [options] of the correct answer.
  int get correctIndex => correctOption.codeUnitAt(0) - 'A'.codeUnitAt(0);

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      questionText: json['question_text'] as String,
      options: <String>[
        json['option_a'] as String,
        json['option_b'] as String,
        json['option_c'] as String,
        json['option_d'] as String,
      ],
      correctOption: (json['correct_option'] as String).toUpperCase(),
      difficulty: (json['difficulty'] as String?) ?? 'medium',
    );
  }
}
