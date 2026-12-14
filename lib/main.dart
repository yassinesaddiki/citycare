// Point d'entrée de l'application.
// 1. Initialise Supabase avec les clés de config.dart
// 2. Prépare les notifications locales
// 3. Crée l'AuthProvider (qui vérifie la session existante)
// 4. Lance l'application
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/notifications/data/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  try {
    await NotificationService.instance.init();
  } catch (_) {
    // Les notifications sont un plus : l'app démarre même si elles échouent.
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(AuthRepository())..init(),
      child: const CityCareApp(),
    ),
  );
}
