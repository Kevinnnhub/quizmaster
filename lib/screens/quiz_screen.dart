import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../providers/quiz_provider.dart';
import '../services/sound_service.dart';
import '../widgets/answer_option_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/quiz_progress_bar.dart';
import '../widgets/timer_ring.dart';
import 'results_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _navigatedToResults = false;

  Future<bool> _confirmExit(BuildContext context) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quit quiz?'),
        content: const Text('Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    if (res == true && context.mounted) {
      context.read<QuizProvider>().reset();
    }
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final allow = await _confirmExit(context);
        if (allow && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<QuizProvider>(
            builder: (_, p, __) => Text(p.selectedCategory?.name ?? 'Quiz'),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              final allow = await _confirmExit(context);
              if (allow && context.mounted) Navigator.of(context).pop();
            },
          ),
        ),
        body: SafeArea(
          child: Consumer<QuizProvider>(
            builder: (context, provider, _) {
              // Jump to results when the quiz finishes.
              if (provider.phase == QuizPhase.finished && !_navigatedToResults) {
                _navigatedToResults = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const ResultsScreen(),
                    ),
                  );
                });
              }

              switch (provider.phase) {
                case QuizPhase.idle:
                case QuizPhase.loading:
                  return const LoadingView(label: 'Loading questions…');
                case QuizPhase.error:
                  return ErrorView(
                    message: provider.errorMessage ?? 'Something went wrong.',
                    onRetry: () {
                      final cat = provider.selectedCategory;
                      if (cat != null) provider.startQuiz(cat);
                    },
                  );
                case QuizPhase.finished:
                  return const LoadingView();
                case QuizPhase.playing:
                case QuizPhase.reveal:
                  return _PlayBody(provider: provider);
              }
            },
          ),
        ),
      ),
    );
  }
}

class _PlayBody extends StatelessWidget {
  final QuizProvider provider;
  const _PlayBody({required this.provider});

  @override
  Widget build(BuildContext context) {
    final Question? q = provider.currentQuestion;
    if (q == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final revealing = provider.phase == QuizPhase.reveal;
    final selected = provider.selectedOptionIndex;
    final correct = q.correctIndex;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: QuizProgressBar(
                  currentIndex: provider.currentIndex,
                  total: provider.questions.length,
                ),
              ),
              const SizedBox(width: 16),
              TimerRing(
                secondsLeft: provider.secondsLeft,
                totalSeconds: QuizProvider.secondsPerQuestion,
              ),
            ],
          ),
          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                q.questionText,
                style: theme.textTheme.titleLarge?.copyWith(height: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),

          for (int i = 0; i < q.options.length; i++)
            AnswerOptionTile(
              letter: String.fromCharCode('A'.codeUnitAt(0) + i),
              text: q.options[i],
              state: _tileState(
                index: i,
                correct: correct,
                selected: selected,
                revealing: revealing,
              ),
              onTap: () {
                if (i == correct) {
                  HapticFeedback.lightImpact();
                  SoundService.instance.playCorrect();
                } else {
                  HapticFeedback.heavyImpact();
                  SoundService.instance.playWrong();
                }
                provider.selectAnswer(i);
              },
            ),

          if (revealing) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                selected == null
                    ? 'Time\'s up!'
                    : (selected == correct ? 'Correct!' : 'Wrong'),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: selected == correct
                      ? Colors.green.shade700
                      : theme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  AnswerTileState _tileState({
    required int index,
    required int correct,
    required int? selected,
    required bool revealing,
  }) {
    if (!revealing) return AnswerTileState.idle;
    if (index == correct) return AnswerTileState.correct;
    if (selected != null && index == selected) {
      return AnswerTileState.wrongSelected;
    }
    return AnswerTileState.dimmed;
  }
}
