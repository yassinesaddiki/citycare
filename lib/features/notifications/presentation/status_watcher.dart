// StatusWatcher : relie les trois morceaux des notifications de statut.
//  1. mémorise les statuts actuels des tickets du citoyen (StatusTracker)
//  2. s'abonne aux UPDATE Realtime de ses tickets (repository)
//  3. à chaque changement de statut, affiche une notification locale.
// StatusListener : widget qui démarre l'écoute à la connexion du citoyen
// et l'arrête à la déconnexion (quand l'écran d'accueil disparaît).
import 'package:material_ui/material_ui.dart';

import '../data/incident_updates_repository.dart';
import '../data/notification_service.dart';
import '../domain/status_tracker.dart';

typedef ShowNotification =
    Future<void> Function(int id, StatusNotification notification);

class StatusWatcher {
  final IncidentUpdatesRepository _repository;
  final ShowNotification _show;
  bool _stopped = false;

  StatusWatcher(this._repository, {ShowNotification? show})
    : _show = show ?? NotificationService.instance.show;

  Future<void> start(String userId) async {
    final tracker = StatusTracker(userId);
    try {
      tracker.remember(await _repository.fetchMyStatuses(userId));
    } catch (_) {
      // Pas de réseau : on écoute quand même, sans statuts de départ.
    }
    if (_stopped) return; // déconnecté pendant le chargement
    _repository.subscribe(userId, (record) {
      final notification = tracker.onUpdate(record);
      if (notification != null) {
        // Même id pour un même ticket : la notification est remplacée.
        _show((record['id'] as String).hashCode, notification);
      }
    });
  }

  void stop() {
    _stopped = true;
    _repository.unsubscribe();
  }
}

class StatusListener extends StatefulWidget {
  final Widget child;

  const StatusListener({super.key, required this.child});

  @override
  State<StatusListener> createState() => _StatusListenerState();
}

class _StatusListenerState extends State<StatusListener> {
  final IncidentUpdatesRepository _repository = IncidentUpdatesRepository();
  late final StatusWatcher _watcher = StatusWatcher(_repository);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await NotificationService.instance.requestPermission();
    } catch (_) {
      // Refus ou erreur : l'app fonctionne sans notifications.
    }
    final userId = _repository.currentUserId;
    if (userId != null && mounted) await _watcher.start(userId);
  }

  @override
  void dispose() {
    _watcher.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
