// Accueil de l'analyste : tableau de bord et carte des incidents.
// Les pages sont pour l'instant des EmptyState : elles seront remplacées
// par les vrais écrans dans les prochaines étapes.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';

class AnalystHomeScreen extends StatelessWidget {
  const AnalystHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Analyste',
      actions: [LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Tableau de bord',
          icon: Icons.bar_chart,
          page: EmptyState(
            icon: Icons.bar_chart,
            message: 'Le tableau de bord arrive bientôt.',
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
