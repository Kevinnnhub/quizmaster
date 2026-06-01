import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';
import '../models/question.dart';
import '../models/score.dart';

// Thrown by SupabaseService when a query fails. The message is safe to show to
// the user — it never includes raw error details from the network layer.
class QuizException implements Exception {
  final String message;
  const QuizException(this.message);
  @override
  String toString() => message;
}

class SupabaseService {
  // Credentials come from a .env file bundled as an asset.
  // - Local dev: copy `.env.example` → `.env` and fill in values.
  // - CI builds: the workflow writes .env from GitHub Secrets before building.
  // See README.md → "Configuration" for full setup.
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.startsWith('YOUR_') &&
      !supabaseAnonKey.startsWith('YOUR_');

  SupabaseClient get _client => Supabase.instance.client;

  Future<List<QuizCategory>> fetchCategories() async {
    try {
      final List<dynamic> rows =
          await _client.from('categories').select().order('name');
      return rows
          .map((dynamic r) => QuizCategory.fromJson(r as Map<String, dynamic>))
          .toList(growable: false);
    } catch (e) {
      throw const QuizException('Could not load categories. Check your connection.');
    }
  }

  // Fetches up to [limit] questions for a category and shuffles them locally.
  // PostgREST has no random ordering, so we over-fetch a bit and shuffle.
  Future<List<Question>> fetchQuestions({
    required int categoryId,
    int limit = 10,
  }) async {
    try {
      final List<dynamic> rows = await _client
          .from('questions')
          .select()
          .eq('category_id', categoryId)
          .limit(limit * 4); // over-fetch so shuffle has variety
      final List<Question> all = rows
          .map((dynamic r) => Question.fromJson(r as Map<String, dynamic>))
          .toList();
      all.shuffle();
      if (all.length <= limit) return all;
      return all.sublist(0, limit);
    } catch (e) {
      throw const QuizException('Could not load questions. Check your connection.');
    }
  }

  Future<void> submitScore(Score score) async {
    try {
      await _client.from('scores').insert(score.toInsertJson());
    } catch (e) {
      throw const QuizException('Could not save your score. Please try again.');
    }
  }

  Future<List<Score>> fetchTopScores({int limit = 10, int? categoryId}) async {
    try {
      final query = _client.from('scores').select();
      final filtered =
          categoryId == null ? query : query.eq('category_id', categoryId);
      final List<dynamic> rows = await filtered
          .order('score', ascending: false)
          .order('created_at', ascending: true)
          .limit(limit);
      return rows
          .map((dynamic r) => Score.fromJson(r as Map<String, dynamic>))
          .toList(growable: false);
    } catch (e) {
      throw const QuizException('Could not load leaderboard. Check your connection.');
    }
  }
}
