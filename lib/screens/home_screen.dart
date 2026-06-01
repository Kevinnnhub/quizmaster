import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../models/category.dart';
import '../providers/quiz_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import 'leaderboard_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Kick off the category load after the first frame so listeners are attached.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadCategories();
    });
  }

  Future<void> _onStart(BuildContext context) async {
    final provider = context.read<QuizProvider>();
    final cat = provider.selectedCategory;
    if (cat == null) return;
    await provider.startQuiz(cat);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    Widget body;
    if (provider.categoriesLoading && provider.categories.isEmpty) {
      body = const LoadingView(label: 'Loading categories…');
    } else if (provider.categoriesError != null && provider.categories.isEmpty) {
      body = ErrorView(
        message: provider.categoriesError!,
        onRetry: provider.loadCategories,
      );
    } else {
      body = _HomeBody(onStart: () => _onStart(context));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('QuizMaster'),
        centerTitle: true,
        actions: const [_ThemeToggleButton()],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  IconData _iconFor(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto,
        ThemeMode.light => Icons.light_mode,
        ThemeMode.dark => Icons.dark_mode,
      };

  String _labelFor(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeModeProvider>();
    return PopupMenuButton<ThemeMode>(
      icon: Icon(_iconFor(themeMode.mode)),
      tooltip: 'Theme',
      position: PopupMenuPosition.under,
      onSelected: (mode) {
        HapticFeedback.selectionClick();
        themeMode.set(mode);
      },
      itemBuilder: (context) => [
        for (final mode in ThemeMode.values)
          PopupMenuItem<ThemeMode>(
            value: mode,
            child: _ThemePreviewRow(
              mode: mode,
              icon: _iconFor(mode),
              label: _labelFor(mode),
              selected: themeMode.mode == mode,
            ),
          ),
      ],
    );
  }
}

// One row in the theme picker. Shows the mode icon, label, a small swatch
// preview of the scheme it would apply, and a check if it's the active mode.
class _ThemePreviewRow extends StatelessWidget {
  final ThemeMode mode;
  final IconData icon;
  final String label;
  final bool selected;

  const _ThemePreviewRow({
    required this.mode,
    required this.icon,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 220,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          _ThemeSwatch(mode: mode),
          const SizedBox(width: 8),
          Icon(
            selected ? Icons.check : null,
            size: 18,
            color: scheme.primary,
          ),
        ],
      ),
    );
  }
}

// Renders a tiny "preview window" of what the app looks like in [mode].
// For ThemeMode.system, splits the swatch diagonally to indicate it follows
// the device.
class _ThemeSwatch extends StatelessWidget {
  final ThemeMode mode;
  const _ThemeSwatch({required this.mode});

  @override
  Widget build(BuildContext context) {
    final light = AppTheme.light.colorScheme;
    final dark = AppTheme.dark.colorScheme;

    Widget pane(ColorScheme s) => Container(
          color: s.surface,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(width: 18, height: 4, color: s.primary),
              const SizedBox(height: 2),
              Container(width: 14, height: 3, color: s.onSurface.withValues(alpha: 0.6)),
              const SizedBox(height: 2),
              Container(width: 14, height: 3, color: s.onSurface.withValues(alpha: 0.3)),
            ],
          ),
        );

    Widget content;
    switch (mode) {
      case ThemeMode.light:
        content = pane(light);
        break;
      case ThemeMode.dark:
        content = pane(dark);
        break;
      case ThemeMode.system:
        content = Row(
          children: [
            Expanded(child: pane(light)),
            Expanded(child: pane(dark)),
          ],
        );
        break;
    }

    return Container(
      width: 44,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

class _HomeBody extends StatelessWidget {
  final VoidCallback onStart;
  const _HomeBody({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final provider = context.watch<QuizProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primaryContainer,
                  scheme.secondaryContainer,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.psychology_alt,
                    size: 48, color: scheme.onPrimaryContainer),
                const SizedBox(height: 12),
                Text(
                  'Test your knowledge',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '10 questions · 15 seconds each',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          Text('Pick a category', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),

          DropdownButtonFormField<QuizCategory>(
            initialValue: provider.selectedCategory,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category_outlined),
              hintText: 'Choose a topic…',
            ),
            items: provider.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                .toList(),
            onChanged: (c) {
              if (c != null) provider.selectCategory(c);
            },
          ),
          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: provider.selectedCategory == null ? null : onStart,
            icon: const Icon(Icons.play_arrow),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Start Quiz', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LeaderboardScreen(),
                ),
              );
            },
            icon: const Icon(Icons.leaderboard_outlined),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Leaderboard', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
