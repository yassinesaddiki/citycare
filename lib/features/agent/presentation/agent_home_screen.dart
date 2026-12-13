// Accueil de l'agent municipal : ses tâches assignées et la carte.
// Les pages sont pour l'instant des EmptyState : elles seront remplacées
// par les vrais écrans dans les prochaines étapes.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';

class AgentHomeScreen extends StatelessWidget {
  const AgentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Agent',
      actions: [LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Mes tâches',
          icon: Icons.assignment_outlined,
          page: EmptyState(
            icon: Icons.assignment_outlined,
            message: 'Aucune tâche assignée pour le moment.',
          ),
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
