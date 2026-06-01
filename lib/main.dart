import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'providers/quiz_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialThemeMode = await ThemeModeProvider.loadInitial();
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
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
