// Accueil du citoyen : signaler un incident et suivre ses signalements.
// Les pages sont pour l'instant des EmptyState : elles seront remplacées
// par les vrais écrans dans les prochaines étapes.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Citoyen',
      actions: [LogoutButton()],
      tabs: [
        RoleTab(
          label: 'Signaler',
          icon: Icons.add_a_photo_outlined,
          page: EmptyState(
            icon: Icons.add_a_photo_outlined,
            message: 'Le formulaire de signalement arrive bientôt.',
          ),
        ),
        RoleTab(
          label: 'Mes signalements',
          icon: Icons.list_alt,
          page: EmptyState(
            icon: Icons.list_alt,
            message: 'Vous n\'avez encore aucun signalement.',
          ),
        ),
      ],
    );
  }
}
