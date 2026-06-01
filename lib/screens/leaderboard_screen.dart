import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/score.dart';
import '../providers/quiz_provider.dart';
import '../services/quiz_data_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final QuizDataService _service = QuizDataService.instance;
  Future<List<Score>>? _future;
  QuizCategory? _filter; // null = All

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _future = _service.fetchTopScores(categoryId: _filter?.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = context.watch<QuizProvider>().categories;
    final dateFmt = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: DropdownButtonFormField<QuizCategory?>(
                initialValue: _filter,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.filter_list),
                  labelText: 'Category',
                ),
                items: <DropdownMenuItem<QuizCategory?>>[
                  const DropdownMenuItem(value: null, child: Text('All')),
                  ...categories.map(
                    (c) => DropdownMenuItem(value: c, child: Text(c.name)),
                  ),
                ],
                onChanged: (c) {
                  setState(() => _filter = c);
                  _refresh();
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _refresh(),
                child: FutureBuilder<List<Score>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const LoadingView(label: 'Loading scores…');
                    }
                    if (snapshot.hasError) {
                      return ErrorView(
                        message: snapshot.error.toString(),
                        onRetry: _refresh,
                      );
                    }
                    final scores = snapshot.data ?? const <Score>[];
                    if (scores.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 56,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'No scores yet — be the first!',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      itemCount: scores.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final s = scores[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: i == 0
                                ? Colors.amber.shade200
                                : i == 1
                                    ? Colors.grey.shade300
                                    : i == 2
                                        ? Colors.brown.shade200
                                        : theme
                                            .colorScheme.surfaceContainerHigh,
                            child: Text(
                              '#${i + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(s.playerName),
                          subtitle: Text(dateFmt.format(s.createdAt.toLocal())),
                          trailing: Text(
                            '${s.score} / ${s.totalQuestions}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
