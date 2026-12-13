// Accueil de l'administrateur : tickets à traiter et gestion des rôles.
// Les pages sont pour l'instant des EmptyState : elles seront remplacées
// par les vrais écrans dans les prochaines étapes.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Admin',
      actions: [LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Boîte de réception',
          icon: Icons.inbox_outlined,
          page: EmptyState(
            icon: Icons.inbox_outlined,
            message: 'Aucun ticket à traiter.',
          ),
        ),
        RoleTab(
          label: 'Utilisateurs',
          icon: Icons.group_outlined,
          page: EmptyState(
            icon: Icons.group_outlined,
            message: 'La gestion des rôles arrive bientôt.',
          ),
        ),
      ],
    );
  }
}
