// Point d'entrée de l'application.
// 1. Initialise Supabase avec les clés de config.dart
// 2. Crée l'AuthProvider (qui vérifie la session existante)
// 3. Lance l'application
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(AuthRepository())..init(),
      child: const CityCareApp(),
    ),
  );
}
