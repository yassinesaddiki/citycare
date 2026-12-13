// Accueil du citoyen : signaler un incident et suivre ses signalements.
// Onglet « Signaler » : bouton vers le formulaire ; « Mes signalements » : la liste.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/role_home_scaffold.dart';
import '../../auth/presentation/logout_button.dart';
import 'my_incidents_screen.dart';
import 'new_incident_screen.dart';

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
          page: _ReportTab(),
        ),
        RoleTab(
          label: 'Mes signalements',
          icon: Icons.list_alt,
          page: MyIncidentsScreen(),
        ),
      ],
    );
  }
}

// Onglet « Signaler » : un message et un bouton qui ouvre le formulaire.
class _ReportTab extends StatelessWidget {
  const _ReportTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const EmptyState(
            icon: Icons.add_a_photo_outlined,
            message:
                'Un lampadaire en panne, une fuite d\'eau, un nid-de-poule ?'
                '\nSignalez-le en moins d\'une minute.',
          ),
          PrimaryButton(
            label: 'Nouveau signalement',
            icon: Icons.add,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NewIncidentScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
