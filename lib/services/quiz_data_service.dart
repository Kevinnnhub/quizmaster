import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/question.dart';
import '../models/score.dart';

// Thrown when something goes wrong loading questions or persisting scores.
// Mirrors the old SupabaseService's QuizException API so callers don't change.
class QuizException implements Exception {
  final String message;
  const QuizException(this.message);
  @override
  String toString() => message;
}

// Offline data layer for QuizMaster.
//
//   - Categories and questions ship in `assets/questions.json` (loaded once,
//     cached in memory).
//   - Scores persist locally on the device via shared_preferences as a
//     JSON-encoded list under the key `leaderboard_scores`. Per-device only —
//     no cross-device sync.
class QuizDataService {
  QuizDataService._();
  static final QuizDataService instance = QuizDataService._();

  static const String _scoresKey = 'leaderboard_scores';
  static const int _maxStoredScores = 100;

  Map<String, dynamic>? _cache;

  Future<Map<String, dynamic>> _data() async {
    if (_cache != null) return _cache!;
    try {
      final raw = await rootBundle.loadString('assets/questions.json');
      _cache = json.decode(raw) as Map<String, dynamic>;
      return _cache!;
    } catch (e) {
      throw const QuizException('Could not load question bank.');
    }
  }

  Future<List<QuizCategory>> fetchCategories() async {
    final data = await _data();
    final list = (data['categories'] as List<dynamic>).cast<Map<String, dynamic>>();
    final cats = list.map(QuizCategory.fromJson).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return cats;
  }

  Future<List<Question>> fetchQuestions({
    required int categoryId,
    int limit = 10,
  }) async {
    final data = await _data();
    final all = (data['questions'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Question.fromJson)
        .where((q) => q.categoryId == categoryId)
        .toList()
      ..shuffle();
    if (all.length <= limit) return all;
    return all.sublist(0, limit);
  }

  Future<void> submitScore(Score score) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_scoresKey) ?? '[]';
      final List<dynamic> stored = json.decode(raw) as List<dynamic>;
      stored.add(<String, dynamic>{
        'id': DateTime.now().microsecondsSinceEpoch,
        'player_name': score.playerName,
        'score': score.score,
        'total_questions': score.totalQuestions,
        'category_id': score.categoryId,
        'created_at': score.createdAt.toIso8601String(),
      });
      // Keep storage bounded — drop the lowest scores when we exceed the cap.
      stored.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
      final trimmed = stored.length <= _maxStoredScores
          ? stored
          : stored.sublist(0, _maxStoredScores);
      await prefs.setString(_scoresKey, json.encode(trimmed));
    } catch (e) {
      throw const QuizException('Could not save your score.');
    }
  }

  Future<List<Score>> fetchTopScores({int limit = 10, int? categoryId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_scoresKey) ?? '[]';
      final List<dynamic> stored = json.decode(raw) as List<dynamic>;
      final filtered = (categoryId == null
              ? stored
              : stored.where((s) =>
                  (s as Map<String, dynamic>)['category_id'] == categoryId))
          .cast<Map<String, dynamic>>()
          .toList()
        ..sort((a, b) {
          final scoreCmp = (b['score'] as int).compareTo(a['score'] as int);
          if (scoreCmp != 0) return scoreCmp;
          // Tie-break: earlier submission ranks higher.
          return (a['created_at'] as String).compareTo(b['created_at'] as String);
        });
      final top = filtered.length <= limit ? filtered : filtered.sublist(0, limit);
      return top.map(Score.fromJson).toList(growable: false);
    } catch (e) {
      throw const QuizException('Could not load leaderboard.');
    }
  }
}
