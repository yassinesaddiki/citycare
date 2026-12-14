// Ticket vu par l'admin : le détail habituel + les boutons d'action.
// Les boutons affichés viennent de StatusRules.nextStatuses(statut, admin) :
// soumis → Valider / Rejeter ; valide → Assigner / Rejeter ; assigne → Réassigner.
// Valider ouvre une feuille : sous-catégorie + priorité (suggestion modifiable).
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/domain/profile.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/priority_rules.dart';
import '../../incidents/domain/status_rules.dart';
import '../../incidents/presentation/incident_detail_screen.dart';
import 'inbox_provider.dart';

class AdminIncidentScreen extends StatelessWidget {
  final Incident incident;

  const AdminIncidentScreen({super.key, required this.incident});

  // Affiche le résultat d'une action : retour à la liste si succès.
  void _done(BuildContext context, String? error, String success) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? success)));
    if (error == null) Navigator.pop(context);
  }

  Future<void> _validate(BuildContext context) async {
    final choice = await showModalBottomSheet<(String, String)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ValidateSheet(incident: incident),
    );
    if (choice == null || !context.mounted) return; // feuille fermée
    final (subcategory, priority) = choice;
    final error = await context.read<InboxProvider>().validate(
      incident,
      subcategory: subcategory,
      priority: priority,
    );
    if (context.mounted) _done(context, error, 'Ticket validé.');
  }

  Future<void> _reject(BuildContext context) async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _RejectSheet(),
    );
    if (reason == null || !context.mounted) return; // feuille fermée
    final error = await context.read<InboxProvider>().reject(incident, reason);
    if (context.mounted) _done(context, error, 'Ticket rejeté.');
  }

  Future<void> _assign(BuildContext context) async {
    final inbox = context.read<InboxProvider>();
    final agentId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _AssignSheet(
        loadAgents: inbox.fetchAgents,
        currentAgentId: incident.agentId,
      ),
    );
    if (agentId == null || !context.mounted) return;
    final error = await inbox.assign(incident, agentId);
    if (context.mounted) _done(context, error, 'Ticket assigné.');
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<InboxProvider>().saving;
    final next = StatusRules.nextStatuses(incident.status, Profile.admin);

    final buttons = <Widget>[
      if (next.contains(StatusRules.rejete))
        OutlinedButton.icon(
          onPressed: saving ? null : () => _reject(context),
          icon: const Icon(Icons.block),
          label: const Text('Rejeter'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
        ),
      if (next.contains(StatusRules.valide))
        FilledButton.icon(
          onPressed: saving ? null : () => _validate(context),
          icon: const Icon(Icons.check),
          label: const Text('Valider'),
        ),
      if (next.contains(StatusRules.assigne))
        FilledButton.icon(
          onPressed: saving ? null : () => _assign(context),
          icon: const Icon(Icons.engineering),
          label: Text(
            incident.status == StatusRules.assigne ? 'Réassigner' : 'Assigner',
          ),
        ),
    ];

    return IncidentDetailScreen(
      incident: incident,
      actions: buttons.isEmpty
          ? null
          : Row(
              children: [
                for (var k = 0; k < buttons.length; k++) ...[
                  if (k > 0) const SizedBox(width: 12),
                  Expanded(child: buttons[k]),
                ],
              ],
            ),
    );
  }
}

// Feuille « Valider » : sous-catégorie obligatoire + priorité finale,
// pré-remplie avec la priorité suggérée (PriorityRules).
// Renvoie (sous-catégorie, priorité).
class _ValidateSheet extends StatefulWidget {
  final Incident incident;

  const _ValidateSheet({required this.incident});

  @override
  State<_ValidateSheet> createState() => _ValidateSheetState();
}

class _ValidateSheetState extends State<_ValidateSheet> {
  late final String _suggested = PriorityRules.suggested(
    widget.incident.category,
    widget.incident.urgency,
  );
  late String _priority = _suggested;
  String? _subcategory;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final incident = widget.incident;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Valider le ticket', style: textTheme.titleLarge),
            const SizedBox(height: 16),

            // 1. Sous-catégorie (obligatoire)
            Text(
              'Sous-catégorie * (${CategoryIcon.label(incident.category)})',
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in PriorityRules.subcategoriesFor(
                  incident.category,
                ))
                  ChoiceChip(
                    label: Text(s),
                    selected: _subcategory == s,
                    onSelected: (_) => setState(() => _subcategory = s),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Priorité finale (suggestion modifiable)
            Text('Priorité', style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Suggérée : ${PriorityRules.label(_suggested)} '
              '(catégorie + urgence « ${Incident.urgencyLabel(incident.urgency)} »)',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final p in PriorityRules.levels)
                  ButtonSegment(value: p, label: Text(PriorityRules.label(p))),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                // Désactivé tant qu'aucune sous-catégorie n'est choisie.
                onPressed: _subcategory == null
                    ? null
                    : () => Navigator.pop(context, (_subcategory!, _priority)),
                child: const Text('Confirmer la validation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Feuille « Rejeter » : un motif est obligatoire. Renvoie le motif choisi.
class _RejectSheet extends StatefulWidget {
  const _RejectSheet();

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  String? _reason;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Motif du rejet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _reason,
              onChanged: (value) => setState(() => _reason = value),
              child: Column(
                children: [
                  for (final r in StatusRules.rejectReasons)
                    RadioListTile<String>(
                      value: r,
                      title: Text(StatusRules.rejectReasonLabel(r)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                // Désactivé tant qu'aucun motif n'est choisi.
                onPressed: _reason == null
                    ? null
                    : () => Navigator.pop(context, _reason),
                child: const Text('Confirmer le rejet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Feuille « Assigner » : liste des agents. Renvoie l'id de l'agent choisi.
class _AssignSheet extends StatefulWidget {
  final Future<List<Profile>> Function() loadAgents;
  final String? currentAgentId;

  const _AssignSheet({required this.loadAgents, this.currentAgentId});

  @override
  State<_AssignSheet> createState() => _AssignSheetState();
}

class _AssignSheetState extends State<_AssignSheet> {
  // Chargé une seule fois, à l'ouverture de la feuille.
  late final Future<List<Profile>> _agents = widget.loadAgents();

  @override
  Widget build(BuildContext context) {
    final currentAgentId = widget.currentAgentId;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Choisir un agent',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<Profile>>(
                future: _agents,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingView(message: 'Chargement des agents…');
                  }
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Impossible de charger les agents.'),
                    );
                  }
                  final agents = snapshot.data!;
                  if (agents.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Aucun agent. Donnez le rôle agent dans '
                          '« Utilisateurs ».',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView(
                    children: [
                      for (final a in agents)
                        ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.engineering),
                          ),
                          title: Text(
                            a.fullName.isEmpty ? 'Sans nom' : a.fullName,
                          ),
                          subtitle: Text(
                            a.id == currentAgentId ? 'Agent actuel' : a.phone,
                          ),
                          // On ne réassigne pas au même agent.
                          enabled: a.id != currentAgentId,
                          onTap: () => Navigator.pop(context, a.id),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
