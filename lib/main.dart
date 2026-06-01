import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_theme.dart';
import 'providers/quiz_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'screens/home_screen.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env first — Supabase creds live here. If the file is missing or
  // empty (e.g. fresh checkout with no local .env), we skip Supabase.initialize
  // and the app falls back to the "not configured" screen.
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // File missing or unreadable; SupabaseService.isConfigured will be false.
  }

  final initialThemeMode = await ThemeModeProvider.loadInitial();

  if (SupabaseService.isConfigured) {
    await Supabase.initialize(
      url: SupabaseService.supabaseUrl,
      anonKey: SupabaseService.supabaseAnonKey,
    );
  }

  runApp(QuizMasterApp(initialThemeMode: initialThemeMode));
}

class QuizMasterApp extends StatelessWidget {
  final ThemeMode initialThemeMode;
  const QuizMasterApp({super.key, this.initialThemeMode = ThemeMode.system});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(
          create: (_) => ThemeModeProvider(initial: initialThemeMode),
        ),
      ],
      child: Consumer<ThemeModeProvider>(
        builder: (context, themeMode, _) => MaterialApp(
          title: 'QuizMaster',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode.mode,
          home: SupabaseService.isConfigured
              ? const HomeScreen()
              : const _NotConfiguredScreen(),
        ),
      ),
    );
  }
}

// Shown when supabaseUrl/anonKey are still placeholders so the user gets a
// helpful message instead of a network failure.
class _NotConfiguredScreen extends StatelessWidget {
  const _NotConfiguredScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('QuizMaster')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.settings_suggest_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Supabase not configured',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              'Open lib/services/supabase_service.dart and fill in '
              'supabaseUrl and supabaseAnonKey, then run the app again. '
              'See README.md for full setup steps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
