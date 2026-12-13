// Widget racine : MaterialApp avec les thèmes clair et sombre.
// Le mode suit le réglage du téléphone (ThemeMode.system).
import 'package:material_ui/material_ui.dart';

import 'core/demo/widgets_demo_screen.dart';
import 'core/theme.dart';

class CityCareApp extends StatelessWidget {
  const CityCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CityCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // TEMPORAIRE : écran de démo des widgets, remplacé plus tard par l'auth.
      home: const WidgetsDemoScreen(),
    );
  }
}
