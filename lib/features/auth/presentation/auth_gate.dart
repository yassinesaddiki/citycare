// AuthGate : premier écran de l'app. Il choisit quoi afficher selon AuthProvider :
// - vérification de la session en cours → chargement
// - personne de connecté → écran de connexion
// - connecté → écran d'accueil correspondant au rôle du profil,
//   enveloppé dans NotificationScope (centre de notifications + direct).
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/loading_view.dart';
import '../../admin/presentation/admin_home_screen.dart';
import '../../agent/presentation/agent_home_screen.dart';
import '../../dashboard/presentation/analyst_home_screen.dart';
import '../../incidents/presentation/citizen_home_screen.dart';
import '../../notifications/presentation/notification_scope.dart';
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

    final Widget home;
    switch (profile.role) {
      case Profile.admin:
        home = const AdminHomeScreen();
      case Profile.agent:
        home = const AgentHomeScreen();
      case Profile.analyste:
        home = const AnalystHomeScreen();
      default:
        home = const CitizenHomeScreen();
    }

    // key : un autre compte = un nouveau scope (nouvelle écoute).
    return NotificationScope(
      key: ValueKey(profile.id),
      userId: profile.id,
      child: home,
    );
  }
}
