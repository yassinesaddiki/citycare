// Ticket vu par l'agent : le détail habituel + les boutons en bas.
// - Itinéraire : ouvre Google Maps (lien https) dans l'application externe.
// - Appeler : seulement si ContactRules.canCallCitizen (tel:).
// - Démarrer (assigne → en_cours) ou Résoudre (en_cours → resolu),
//   selon StatusRules.nextStatuses(statut, agent).
//   Résoudre ouvre la caméra : la photo « après » est obligatoire.
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/domain/profile.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';
import '../../incidents/presentation/incident_detail_screen.dart';
import '../domain/contact_rules.dart';
import 'tasks_provider.dart';

class AgentIncidentScreen extends StatefulWidget {
  final Incident incident;

  const AgentIncidentScreen({super.key, required this.incident});

  @override
  State<AgentIncidentScreen> createState() => _AgentIncidentScreenState();
}

class _AgentIncidentScreenState extends State<AgentIncidentScreen> {
  // Auteur du ticket, chargé une seule fois (pour le bouton « Appeler »).
  late final Future<Profile?> _reporter = context
      .read<TasksProvider>()
      .fetchReporter(widget.incident);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Affiche le résultat d'une action : retour à la liste si succès.
  void _done(String? error, String success) {
    if (!mounted) return;
    _showMessage(error ?? success);
    if (error == null) Navigator.pop(context);
  }

  // Ouvre un lien (tel: ou https) dans l'application externe.
  Future<void> _open(Uri uri, String errorMessage) async {
    bool ok;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) _showMessage(errorMessage);
  }

  Future<void> _start() async {
    final error = await context.read<TasksProvider>().start(widget.incident);
    _done(error, 'Intervention démarrée.');
  }

  Future<void> _resolve() async {
    final tasks = context.read<TasksProvider>();
    // 1. Photo « après » prise sur place avec la caméra.
    XFile? photo;
    try {
      photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
    } catch (_) {
      if (mounted) _showMessage('Impossible d\'ouvrir la caméra.');
      return;
    }
    if (photo == null || !mounted) return; // caméra annulée

    // 2. Confirmation avec l'aperçu de la photo.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Résoudre le ticket ?'),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(photo!.path), height: 220, fit: BoxFit.cover),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // 3. Envoi de la photo puis changement de statut.
    final error = await tasks.resolve(widget.incident, photo);
    _done(error, 'Ticket résolu.');
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<TasksProvider>().saving;
    final incident = widget.incident;
    final next = StatusRules.nextStatuses(incident.status, Profile.agent);
    final directions = ContactRules.directionsUri(incident);

    return IncidentDetailScreen(
      incident: incident,
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ligne contact : Itinéraire + Appeler (si autorisé).
          FutureBuilder<Profile?>(
            future: _reporter,
            builder: (context, snapshot) {
              final reporter = snapshot.data;
              final canCall = ContactRules.canCallCitizen(incident, reporter);
              return Row(
                children: [
                  if (directions != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _open(
                          directions,
                          'Impossible d\'ouvrir Google Maps.',
                        ),
                        icon: const Icon(Icons.directions),
                        label: const Text('Itinéraire'),
                      ),
                    ),
                  if (directions != null && canCall) const SizedBox(width: 12),
                  if (canCall)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _open(
                          ContactRules.phoneUri(reporter!.phone),
                          'Impossible de lancer l\'appel.',
                        ),
                        icon: const Icon(Icons.phone),
                        label: const Text('Appeler le citoyen'),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),

          // Ligne statut : Démarrer ou Résoudre.
          if (next.contains(StatusRules.enCours))
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: saving ? null : _start,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Démarrer'),
              ),
            ),
          if (next.contains(StatusRules.resolu))
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: saving ? null : _resolve,
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_camera),
                label: Text(saving ? 'Envoi…' : 'Résoudre (photo après)'),
              ),
            ),
        ],
      ),
    );
  }
}
