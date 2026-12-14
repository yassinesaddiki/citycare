// Accueil de l'agent municipal : ses tâches assignées et la carte
// des tickets ouverts (même carte que le citoyen).
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import '../../map/presentation/public_map_screen.dart';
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
          page: PublicMapScreen(),
        ),
      ],
    );
  }
}
