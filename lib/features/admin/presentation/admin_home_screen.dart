// Accueil de l'administrateur : boîte de réception des tickets
// et gestion des rôles des utilisateurs.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import 'inbox_screen.dart';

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
          page: InboxScreen(),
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
