// Accueil de l'administrateur : boîte de réception des tickets,
// carte des tickets ouverts (même carte que le citoyen)
// et gestion des rôles des utilisateurs.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import '../../map/presentation/public_map_screen.dart';
import '../../notifications/presentation/notification_bell.dart';
import 'inbox_screen.dart';
import 'users_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Admin',
      actions: [NotificationBell(), LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Boîte de réception',
          icon: Icons.inbox_outlined,
          page: InboxScreen(),
        ),
        RoleTab(
          label: 'Carte',
          icon: Icons.map_outlined,
          page: PublicMapScreen(),
        ),
        RoleTab(
          label: 'Utilisateurs',
          icon: Icons.group_outlined,
          page: UsersScreen(),
        ),
      ],
    );
  }
}
