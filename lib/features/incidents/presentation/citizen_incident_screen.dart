// Ticket vu par son auteur (citoyen) : le détail habituel + ses actions.
// Les boutons affichés dépendent de StatusRules :
//  - resolu        → « Confirmer la résolution » (passe à cloture)
//  - statut ouvert → « Clôturer : signalé par erreur »
//  - ni cloture ni rejete → « Modifier »
//  - soumis ou valide     → « Supprimer »
// Après une action réussie, on revient à la liste (déjà rechargée).
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/domain/profile.dart';
import '../domain/incident.dart';
import '../domain/status_rules.dart';
import 'edit_incident_screen.dart';
import 'incident_detail_screen.dart';
import 'my_incidents_provider.dart';

class CitizenIncidentScreen extends StatelessWidget {
  final Incident incident;

  const CitizenIncidentScreen({super.key, required this.incident});

  // Demande une confirmation avant une action définitive.
  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  // Affiche le résultat : SnackBar, puis retour à la liste si succès.
  void _done(BuildContext context, String? error, String success) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? success)));
    if (error == null) Navigator.pop(context);
  }

  Future<void> _close(BuildContext context) async {
    final resolved = incident.status == StatusRules.resolu;
    final ok = await _confirm(
      context,
      title: resolved ? 'Confirmer la résolution ?' : 'Clôturer le ticket ?',
      message: resolved
          ? 'Le problème est bien réglé ? Le ticket sera clôturé.'
          : 'Le ticket a été signalé par erreur ? Il sera clôturé et ne '
                'sera plus traité. Cette action est définitive.',
      confirmLabel: resolved ? 'Confirmer' : 'Clôturer',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<MyIncidentsProvider>().close(incident);
    if (context.mounted) {
      _done(
        context,
        error,
        resolved ? 'Merci ! Ticket clôturé.' : 'Ticket clôturé.',
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: 'Supprimer le ticket ?',
      message: 'Le signalement ${incident.code} sera définitivement supprimé.',
      confirmLabel: 'Supprimer',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<MyIncidentsProvider>().delete(incident);
    if (context.mounted) _done(context, error, 'Ticket supprimé.');
  }

  Future<void> _edit(BuildContext context) async {
    final provider = context.read<MyIncidentsProvider>();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: EditIncidentScreen(incident: incident),
        ),
      ),
    );
    // Ticket modifié : ce détail est périmé, retour à la liste rechargée.
    if (saved == true && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<MyIncidentsProvider>().saving;
    final status = incident.status;
    final canClose = StatusRules.canTransition(
      status,
      StatusRules.cloture,
      Profile.citoyen,
    );
    final canEdit = StatusRules.citizenCanEdit(status);
    final canDelete = StatusRules.citizenCanDelete(status);

    final small = <Widget>[
      if (canEdit)
        OutlinedButton.icon(
          onPressed: saving ? null : () => _edit(context),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Modifier'),
        ),
      if (canDelete)
        OutlinedButton.icon(
          onPressed: saving ? null : () => _delete(context),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Supprimer'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
        ),
    ];

    if (!canClose && small.isEmpty) {
      return IncidentDetailScreen(incident: incident); // cloture ou rejete
    }

    return IncidentDetailScreen(
      incident: incident,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canClose && status == StatusRules.resolu)
            FilledButton.icon(
              onPressed: saving ? null : () => _close(context),
              icon: const Icon(Icons.task_alt),
              label: const Text('Confirmer la résolution'),
            ),
          if (canClose && status != StatusRules.resolu)
            TextButton.icon(
              onPressed: saving ? null : () => _close(context),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Clôturer : signalé par erreur'),
            ),
          if (small.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (var k = 0; k < small.length; k++) ...[
                  if (k > 0) const SizedBox(width: 12),
                  Expanded(child: small[k]),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
