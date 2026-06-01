import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/question.dart';
import '../models/score.dart';
import '../services/sound_service.dart';
import '../services/quiz_data_service.dart';

enum QuizPhase { idle, loading, playing, reveal, finished, error }

class QuizProvider extends ChangeNotifier {
  QuizProvider({QuizDataService? service})
      : _service = service ?? QuizDataService.instance;

  final QuizDataService _service;

  // ---- Categories (home screen) -------------------------------------------
  List<QuizCategory> _categories = const [];
  List<QuizCategory> get categories => _categories;

  bool _categoriesLoading = false;
  bool get categoriesLoading => _categoriesLoading;

  String? _categoriesError;
  String? get categoriesError => _categoriesError;

  // ---- Quiz state ---------------------------------------------------------
  static const int secondsPerQuestion = 15;
  static const Duration revealDelay = Duration(milliseconds: 1200);

  QuizCategory? _selectedCategory;
  QuizCategory? get selectedCategory => _selectedCategory;

  List<Question> _questions = const [];
  List<Question> get questions => _questions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  int? _selectedOptionIndex;
  int? get selectedOptionIndex => _selectedOptionIndex;

  int _score = 0;
  int get score => _score;

  int _secondsLeft = secondsPerQuestion;
  int get secondsLeft => _secondsLeft;

  QuizPhase _phase = QuizPhase.idle;
  QuizPhase get phase => _phase;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  DateTime? _startedAt;
  DateTime? _finishedAt;
  Duration get elapsed {
    if (_startedAt == null) return Duration.zero;
    final end = _finishedAt ?? DateTime.now();
    return end.difference(_startedAt!);
  }

  Question? get currentQuestion =>
      (_currentIndex >= 0 && _currentIndex < _questions.length)
          ? _questions[_currentIndex]
          : null;

  Timer? _ticker;
  Timer? _revealTimer;

  // ---- Category loading ---------------------------------------------------

  Future<void> loadCategories() async {
    _categoriesLoading = true;
    _categoriesError = null;
    notifyListeners();
    try {
      _categories = await _service.fetchCategories();
    } on QuizException catch (e) {
      _categoriesError = e.message;
    } finally {
      _categoriesLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(QuizCategory c) {
    _selectedCategory = c;
    notifyListeners();
  }

  // ---- Quiz lifecycle -----------------------------------------------------

  Future<void> startQuiz(QuizCategory category) async {
    _cancelTimers();
    _selectedCategory = category;
    _phase = QuizPhase.loading;
    _errorMessage = null;
    _questions = const [];
    _currentIndex = 0;
    _selectedOptionIndex = null;
    _score = 0;
    _secondsLeft = secondsPerQuestion;
    _startedAt = null;
    _finishedAt = null;
    notifyListeners();

    try {
      final qs = await _service.fetchQuestions(categoryId: category.id);
      if (qs.isEmpty) {
        _phase = QuizPhase.error;
        _errorMessage = 'No questions found in this category yet.';
        notifyListeners();
        return;
      }
      _questions = qs;
      _phase = QuizPhase.playing;
      _startedAt = DateTime.now();
      _startTicker();
      notifyListeners();
    } on QuizException catch (e) {
      _phase = QuizPhase.error;
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  void selectAnswer(int optionIndex) {
    if (_phase != QuizPhase.playing) return;
    _cancelTimers();
    _selectedOptionIndex = optionIndex;
    final q = currentQuestion;
    if (q != null && optionIndex == q.correctIndex) {
      _score += 1;
    }
    _phase = QuizPhase.reveal;
    notifyListeners();
    _revealTimer = Timer(revealDelay, _advance);
  }

  void _timeOut() {
    if (_phase != QuizPhase.playing) return;
    _cancelTimers();
    HapticFeedback.heavyImpact();
    SoundService.instance.playWrong();
    _selectedOptionIndex = null; // no answer
    _phase = QuizPhase.reveal;
    notifyListeners();
    _revealTimer = Timer(revealDelay, _advance);
  }

  void _advance() {
    _revealTimer = null;
    if (_currentIndex + 1 >= _questions.length) {
      _finish();
      return;
    }
    _currentIndex += 1;
    _selectedOptionIndex = null;
    _secondsLeft = secondsPerQuestion;
    _phase = QuizPhase.playing;
    notifyListeners();
    _startTicker();
  }

  void _finish() {
    _cancelTimers();
    _finishedAt = DateTime.now();
    _phase = QuizPhase.finished;
    notifyListeners();
  }

  // ---- Score submission ---------------------------------------------------

  Future<bool> submitScore(String playerName) async {
    final cat = _selectedCategory;
    final trimmed = playerName.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Please enter your name.';
      notifyListeners();
      return false;
    }
    final s = Score(
      playerName: trimmed,
      score: _score,
      totalQuestions: _questions.length,
      categoryId: cat?.id,
      createdAt: DateTime.now(),
    );
    try {
      await _service.submitScore(s);
      return true;
    } on QuizException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  // ---- Reset --------------------------------------------------------------

  void reset() {
    _cancelTimers();
    _questions = const [];
    _currentIndex = 0;
    _selectedOptionIndex = null;
    _score = 0;
    _secondsLeft = secondsPerQuestion;
    _phase = QuizPhase.idle;
    _errorMessage = null;
    _startedAt = null;
    _finishedAt = null;
    notifyListeners();
  }

  // ---- Internals ----------------------------------------------------------

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_phase != QuizPhase.playing) return;
      _secondsLeft -= 1;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        _timeOut();
      } else {
        notifyListeners();
      }
    });
  }

  void _cancelTimers() {
    _ticker?.cancel();
    _ticker = null;
    _revealTimer?.cancel();
    _revealTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
