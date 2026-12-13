// Widget racine : MaterialApp avec les thèmes clair et sombre.
// Le mode suit le réglage du téléphone (ThemeMode.system).
// Le premier écran est AuthGate (connexion ou accueil selon le rôle).
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/auth/presentation/auth_gate.dart';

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
      home: const AuthGate(),
    );
  }
}
