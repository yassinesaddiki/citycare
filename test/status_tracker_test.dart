// Tests de StatusTracker : quand afficher une notification de statut,
// et avec quel texte en français.
import 'package:citycare/features/notifications/domain/status_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> row(
  String status, {
  String id = 't1',
  String reporter = 'moi',
  String? reason,
}) {
  return {
    'id': id,
    'code': 'CC-20261214-0001',
    'status': status,
    'reporter_id': reporter,
    'reject_reason': reason,
  };
}

void main() {
  late StatusTracker tracker;

  setUp(() {
    tracker = StatusTracker('moi')..remember({'t1': 'soumis'});
  });

  test('changement de statut de mon ticket : notification', () {
    final n = tracker.onUpdate(row('valide'));
    expect(n, isNotNull);
    expect(n!.title, 'Signalement CC-20261214-0001');
    expect(n.body, contains('validé'));
  });

  test('statut inchangé (ex : « Moi aussi » d\'un autre) : rien', () {
    expect(tracker.onUpdate(row('soumis')), isNull);
  });

  test('ticket d\'un autre citoyen : rien', () {
    expect(tracker.onUpdate(row('valide', reporter: 'autre')), isNull);
  });

  test('le même statut reçu deux fois ne notifie qu\'une fois', () {
    expect(tracker.onUpdate(row('assigne')), isNotNull);
    expect(tracker.onUpdate(row('assigne')), isNull);
    expect(tracker.onUpdate(row('en_cours')), isNotNull);
  });

  test('rejet : le motif est affiché en français', () {
    final n = tracker.onUpdate(row('rejete', reason: 'doublon'));
    expect(n!.body, 'Votre signalement a été rejeté. Motif : Doublon.');
  });

  test('ticket inconnu encore soumis : rien ; puis validé : notification', () {
    expect(tracker.onUpdate(row('soumis', id: 't2')), isNull);
    expect(tracker.onUpdate(row('valide', id: 't2')), isNotNull);
  });

  test('ticket inconnu déjà avancé : notification', () {
    expect(tracker.onUpdate(row('resolu', id: 't3')), isNotNull);
  });

  test('ligne incomplète : rien', () {
    expect(tracker.onUpdate({'id': 't1'}), isNull);
  });

  test('chaque statut suivi a un message', () {
    for (final s in ['valide', 'assigne', 'en_cours', 'resolu', 'cloture']) {
      expect(StatusTracker.message(s, null), isNotNull, reason: s);
    }
    expect(StatusTracker.message('soumis', null), isNull);
  });
}
