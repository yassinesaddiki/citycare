// Boîte de réception de l'admin : tickets à valider, à assigner, assignés.
// Tirer vers le bas pour actualiser ; toucher un ticket pour agir dessus.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/incident_card.dart';
import '../../../core/widgets/loading_view.dart';
import '../../incidents/domain/deadline_rules.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';
import '../data/admin_repository.dart';
import 'admin_incident_screen.dart';
import 'inbox_provider.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InboxProvider(AdminRepository())..load(),
      child: const _InboxView(),
    );
  }
}

class _InboxView extends StatelessWidget {
  const _InboxView();

  static String tabLabel(String status) {
    switch (status) {
      case StatusRules.soumis:
        return 'À valider';
      case StatusRules.valide:
        return 'À assigner';
      default:
        return 'Assignés';
    }
  }

  static String emptyMessage(String status) {
    switch (status) {
      case StatusRules.soumis:
        return 'Aucun ticket à valider.';
      case StatusRules.valide:
        return 'Aucun ticket à assigner.';
      default:
        return 'Aucun ticket assigné.';
    }
  }

  static String? place(Incident i) {
    if (i.address != null && i.address!.isNotEmpty) return i.address;
    if (i.latitude == null || i.longitude == null) return null;
    return '${i.latitude!.toStringAsFixed(5)}, '
        '${i.longitude!.toStringAsFixed(5)}';
  }

  Future<void> _refresh(BuildContext context) async {
    final inbox = context.read<InboxProvider>();
    await inbox.load();
    if (inbox.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(inbox.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<InboxProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final s in InboxProvider.tabs)
                  ButtonSegment(value: s, label: Text(tabLabel(s))),
              ],
              selected: {inbox.tab},
              onSelectionChanged: (s) => inbox.setTab(s.first),
            ),
          ),
        ),
        Expanded(child: _buildList(context, inbox)),
      ],
    );
  }

  Widget _buildList(BuildContext context, InboxProvider inbox) {
    if (inbox.loading && inbox.incidents.isEmpty) {
      return const LoadingView(message: 'Chargement des tickets…');
    }
    if (inbox.error != null && inbox.incidents.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: inbox.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: inbox.incidents.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 120),
                EmptyState(
                  icon: Icons.inbox_outlined,
                  message: emptyMessage(inbox.tab),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: inbox.incidents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final incident = inbox.incidents[index];
                return IncidentCard(
                  code: incident.code,
                  category: incident.category,
                  status: incident.status,
                  address: place(incident),
                  createdAt: incident.createdAt?.toLocal(),
                  // Badge rouge si le ticket a dépassé son échéance.
                  isLate: DeadlineRules.isLate(incident, DateTime.now()),
                  // On passe le même InboxProvider à l'écran du ticket.
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: inbox,
                        child: AdminIncidentScreen(incident: incident),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
