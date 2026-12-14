// Accueil de l'analyste (lecture seule) : tableau de bord et carte
// des tickets ouverts.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import '../../map/presentation/public_map_screen.dart';
import 'dashboard_screen.dart';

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
          page: DashboardScreen(),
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
