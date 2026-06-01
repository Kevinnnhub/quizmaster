class Score {
  final int? id; // null before insert, set after Supabase returns the row
  final String playerName;
  final int score;
  final int totalQuestions;
  final int? categoryId;
  final DateTime createdAt;

  const Score({
    this.id,
    required this.playerName,
    required this.score,
    required this.totalQuestions,
    this.categoryId,
    required this.createdAt,
  });

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      id: json['id'] as int?,
      playerName: json['player_name'] as String,
      score: json['score'] as int,
      totalQuestions: json['total_questions'] as int,
      categoryId: json['category_id'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson() => <String, dynamic>{
        'player_name': playerName,
        'score': score,
        'total_questions': totalQuestions,
        if (categoryId != null) 'category_id': categoryId,
      };
}
