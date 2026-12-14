// Tests de StatusWatcher avec un faux repository (sans Supabase ni
// vraie notification) : on simule des UPDATE Realtime.
import 'package:citycare/features/notifications/data/incident_updates_repository.dart';
import 'package:citycare/features/notifications/domain/status_tracker.dart';
import 'package:citycare/features/notifications/presentation/status_watcher.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeUpdatesRepository extends IncidentUpdatesRepository {
  void Function(Map<String, dynamic>)? listener;
  bool unsubscribed = false;

  @override
  Future<Map<String, String>> fetchMyStatuses(String userId) async =>
      {'t1': 'soumis'};

  @override
  void subscribe(String userId, void Function(Map<String, dynamic>) onUpdate) {
    listener = onUpdate;
  }

  @override
  void unsubscribe() => unsubscribed = true;
}

void main() {
  late FakeUpdatesRepository repo;
  late List<StatusNotification> shown;
  late StatusWatcher watcher;

  setUp(() {
    repo = FakeUpdatesRepository();
    shown = [];
    watcher = StatusWatcher(repo, show: (id, n) async => shown.add(n));
  });

  Map<String, dynamic> row(String status) => {
    'id': 't1',
    'code': 'CC-20261214-0001',
    'status': status,
    'reporter_id': 'moi',
  };

  test('affiche une notification quand le statut change', () async {
    await watcher.start('moi');
    repo.listener!(row('soumis')); // ex : « Moi aussi » → rien
    repo.listener!(row('valide'));
    expect(shown.length, 1);
    expect(shown.single.body, contains('validé'));
  });

  test('stop() arrête l\'écoute', () async {
    await watcher.start('moi');
    watcher.stop();
    expect(repo.unsubscribed, true);
  });

  test('stop() avant la fin du démarrage : pas d\'abonnement', () async {
    final starting = watcher.start('moi');
    watcher.stop();
    await starting;
    expect(repo.listener, isNull);
  });
}
