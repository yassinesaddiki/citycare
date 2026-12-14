// AuthGate : premier écran de l'app. Il choisit quoi afficher selon AuthProvider :
// - vérification de la session en cours → chargement
// - personne de connecté → écran de connexion
// - connecté → écran d'accueil correspondant au rôle du profil
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/loading_view.dart';
import '../../admin/presentation/admin_home_screen.dart';
import '../../agent/presentation/agent_home_screen.dart';
import '../../dashboard/presentation/analyst_home_screen.dart';
import '../../incidents/presentation/citizen_home_screen.dart';
import '../../notifications/presentation/status_watcher.dart';
import '../domain/profile.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.initializing) {
      return const Scaffold(body: LoadingView(message: 'Chargement...'));
    }

    final profile = auth.profile;
    if (profile == null) return const LoginScreen();

    switch (profile.role) {
      case Profile.admin:
        return const AdminHomeScreen();
      case Profile.agent:
        return const AgentHomeScreen();
      case Profile.analyste:
        return const AnalystHomeScreen();
      default:
        // Le citoyen reçoit une notification quand le statut d'un de ses
        // tickets change (Realtime, tant que l'app est ouverte).
        return const StatusListener(child: CitizenHomeScreen());
    }
  }
}
