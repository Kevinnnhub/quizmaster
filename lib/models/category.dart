class QuizCategory {
  final int id;
  final String name;

  const QuizCategory({required this.id, required this.name});

  factory QuizCategory.fromJson(Map<String, dynamic> json) {
    return QuizCategory(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is QuizCategory && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'QuizCategory($id, $name)';
}
