// Accueil de l'agent municipal : ses tâches assignées et la carte.
// La carte est pour l'instant un EmptyState : elle sera remplacée
// par le vrai écran dans une prochaine étape.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import '../../notifications/presentation/notification_bell.dart';
import 'tasks_screen.dart';

class AgentHomeScreen extends StatelessWidget {
  const AgentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Agent',
      actions: [NotificationBell(), LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Mes tâches',
          icon: Icons.assignment_outlined,
          page: TasksScreen(),
        ),
        RoleTab(
          label: 'Carte',
          icon: Icons.map_outlined,
          page: EmptyState(
            icon: Icons.map_outlined,
            message: 'La carte des incidents arrive bientôt.',
          ),
        ),
      ],
    );
  }
}
