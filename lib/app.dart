import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'services/progress_service.dart';

class WordLearnApp extends StatefulWidget {
  const WordLearnApp({super.key});

  static _WordLearnAppState of(BuildContext context) {
    return context.findAncestorStateOfType<_WordLearnAppState>()!;
  }

  @override
  State<WordLearnApp> createState() => _WordLearnAppState();
}

class _WordLearnAppState extends State<WordLearnApp> {
  final _service = ProgressService();

  void toggleTheme() {
    setState(() {
      _service.setDarkMode(!_service.isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'শব্দ শিখি',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      themeMode: _service.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
