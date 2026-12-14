// Onglet « Mes signalements » : liste des tickets du citoyen
// (du plus récent au plus ancien), actualisée en tirant vers le bas.
// Toucher un ticket ouvre son détail avec les actions du citoyen.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/incident_card.dart';
import '../../../core/widgets/loading_view.dart';
import '../data/incident_repository.dart';
import '../domain/incident.dart';
import 'citizen_incident_screen.dart';
import 'my_incidents_provider.dart';

class MyIncidentsScreen extends StatelessWidget {
  const MyIncidentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyIncidentsProvider(IncidentRepository())..load(),
      child: const _MyIncidentsList(),
    );
  }
}

class _MyIncidentsList extends StatelessWidget {
  const _MyIncidentsList();

  // Lieu affiché sur la carte : adresse saisie, sinon coordonnées GPS.
  static String? place(Incident i) {
    if (i.address != null && i.address!.isNotEmpty) return i.address;
    if (i.latitude == null || i.longitude == null) return null;
    return '${i.latitude!.toStringAsFixed(5)}, '
        '${i.longitude!.toStringAsFixed(5)}';
  }

  Future<void> _refresh(BuildContext context) async {
    final provider = context.read<MyIncidentsProvider>();
    await provider.load();
    if (provider.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyIncidentsProvider>();

    // Premier chargement : rien à afficher encore.
    if (provider.loading && provider.incidents.isEmpty) {
      return const LoadingView(message: 'Chargement de vos signalements…');
    }

    // Erreur sans données : message + bouton Réessayer.
    if (provider.error != null && provider.incidents.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: provider.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: provider.incidents.isEmpty
          // ListView pour que le geste « tirer pour actualiser » marche.
          ? ListView(
              children: const [
                SizedBox(height: 120),
                EmptyState(
                  icon: Icons.list_alt,
                  message: 'Vous n\'avez encore aucun signalement.',
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: provider.incidents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final incident = provider.incidents[index];
                return IncidentCard(
                  code: incident.code,
                  category: incident.category,
                  status: incident.status,
                  address: place(incident),
                  createdAt: incident.createdAt?.toLocal(),
                  onTap: () => Navigator.push(
                    context,
                    // Même provider pour le détail : ses actions
                    // rechargent cette liste.
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: provider,
                        child: CitizenIncidentScreen(incident: incident),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
