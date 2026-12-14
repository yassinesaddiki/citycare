// Tests des notifications : modèle AppNotification et NotificationRules
// (qui prévenir, avec quel texte, à chaque changement de statut).
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/notifications/domain/app_notification.dart';
import 'package:citycare/features/notifications/domain/notification_rules.dart';
import 'package:flutter_test/flutter_test.dart';

const ticket = Incident(
  id: 't1',
  code: 'CC-20261214-0001',
  category: 'eau',
  reporterId: 'citoyen-1',
);

void main() {
  reassignTests();

  group('NotificationRules.forStatusChange', () {
    test('validé : seul l\'auteur est prévenu', () {
      final list = NotificationRules.forStatusChange(ticket, 'valide');
      expect(list.length, 1);
      expect(list.single.userId, 'citoyen-1');
      expect(list.single.incidentId, 't1');
      expect(list.single.title, 'Signalement CC-20261214-0001');
      expect(list.single.body, contains('validé'));
    });

    test('assigné : l\'auteur ET l\'agent choisi sont prévenus', () {
      final list = NotificationRules.forStatusChange(
        ticket,
        'assigne',
        agentId: 'agent-a',
      );
      expect(list.map((n) => n.userId), ['citoyen-1', 'agent-a']);
      expect(list.last.body, 'Un nouveau ticket vous a été assigné.');
    });

    test('rejeté : motif en français', () {
      final list = NotificationRules.forStatusChange(
        ticket,
        'rejete',
        rejectReason: 'hors_competence',
      );
      expect(
        list.single.body,
        'Votre signalement a été rejeté. Motif : Hors compétence.',
      );
    });

    test('en cours et résolu : l\'auteur est prévenu', () {
      expect(
        NotificationRules.forStatusChange(ticket, 'en_cours'),
        hasLength(1),
      );
      expect(NotificationRules.forStatusChange(ticket, 'resolu'), hasLength(1));
    });

    test('clôturé : personne (c\'est le citoyen qui clôture)', () {
      expect(NotificationRules.forStatusChange(ticket, 'cloture'), isEmpty);
    });

    test('ticket sans auteur connu : pas de notification auteur', () {
      const noReporter = Incident(id: 't2', code: 'C', category: 'eau');
      expect(NotificationRules.forStatusChange(noReporter, 'valide'), isEmpty);
    });
  });

  group('AppNotification', () {
    test('fromMap / toMap', () {
      final n = AppNotification.fromMap({
        'id': 'n1',
        'user_id': 'u1',
        'incident_id': 't1',
        'title': 'T',
        'body': 'B',
        'is_read': false,
        'created_at': '2026-12-14T10:00:00Z',
      });
      expect(n.createdAt, DateTime.utc(2026, 12, 14, 10));
      expect(n.toMap(), {
        'user_id': 'u1',
        'incident_id': 't1',
        'title': 'T',
        'body': 'B',
      });
      expect(n.markedRead().isRead, true);
      expect(n.markedRead().id, 'n1');
    });
  });
}

void reassignTests() {
  test('réassignation : seul le nouvel agent est prévenu', () {
    const assigned = Incident(
      id: 't1',
      code: 'C',
      category: 'eau',
      status: 'assigne',
      reporterId: 'citoyen-1',
      agentId: 'agent-a',
    );
    final list = NotificationRules.forStatusChange(
      assigned,
      'assigne',
      agentId: 'agent-b',
    );
    expect(list.map((n) => n.userId), ['agent-b']);
  });
}
