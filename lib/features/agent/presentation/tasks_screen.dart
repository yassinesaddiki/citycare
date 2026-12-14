// « Mes tâches » de l'agent : tickets à faire (assignés) et en cours.
// Tirer vers le bas pour actualiser ; toucher un ticket pour agir dessus.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/incident_card.dart';
import '../../../core/widgets/loading_view.dart';
import '../../incidents/domain/deadline_rules.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';
import '../data/agent_repository.dart';
import 'agent_incident_screen.dart';
import 'tasks_provider.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TasksProvider(AgentRepository())..load(),
      child: const _TasksView(),
    );
  }
}

class _TasksView extends StatelessWidget {
  const _TasksView();

  static String tabLabel(String status) =>
      status == StatusRules.assigne ? 'À faire' : 'En cours';

  static String emptyMessage(String status) => status == StatusRules.assigne
      ? 'Aucune tâche à faire.'
      : 'Aucune tâche en cours.';

  static String? place(Incident i) {
    if (i.address != null && i.address!.isNotEmpty) return i.address;
    if (i.latitude == null || i.longitude == null) return null;
    return '${i.latitude!.toStringAsFixed(5)}, '
        '${i.longitude!.toStringAsFixed(5)}';
  }

  Future<void> _refresh(BuildContext context) async {
    final tasks = context.read<TasksProvider>();
    await tasks.load();
    if (tasks.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tasks.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final s in TasksProvider.tabs)
                  ButtonSegment(value: s, label: Text(tabLabel(s))),
              ],
              selected: {tasks.tab},
              onSelectionChanged: (s) => tasks.setTab(s.first),
            ),
          ),
        ),
        Expanded(child: _buildList(context, tasks)),
      ],
    );
  }

  Widget _buildList(BuildContext context, TasksProvider tasks) {
    if (tasks.loading && tasks.incidents.isEmpty) {
      return const LoadingView(message: 'Chargement des tâches…');
    }
    if (tasks.error != null && tasks.incidents.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: tasks.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: tasks.incidents.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 120),
                EmptyState(
                  icon: Icons.assignment_outlined,
                  message: emptyMessage(tasks.tab),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: tasks.incidents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final incident = tasks.incidents[index];
                return IncidentCard(
                  code: incident.code,
                  category: incident.category,
                  status: incident.status,
                  address: place(incident),
                  createdAt: incident.createdAt?.toLocal(),
                  // Badge rouge si le ticket a dépassé son échéance.
                  isLate: DeadlineRules.isLate(incident, DateTime.now()),
                  // On passe le même TasksProvider à l'écran du ticket.
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: tasks,
                        child: AgentIncidentScreen(incident: incident),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
