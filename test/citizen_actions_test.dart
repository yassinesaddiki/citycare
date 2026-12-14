// Tests des actions du citoyen sur son ticket (MyIncidentsProvider) :
// confirmer la résolution, clôturer, modifier, supprimer.
// Faux repository : garde en mémoire les appels, sans Supabase.
import 'package:citycare/features/incidents/data/incident_repository.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/incidents/presentation/citizen_incident_screen.dart';
import 'package:citycare/features/incidents/presentation/my_incidents_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FakeActionsRepository extends IncidentRepository {
  final List<Map<String, dynamic>> updates = [];
  final List<String> deleted = [];
  int loads = 0;
  bool changed = false; // simule un ticket modifié entre-temps

  @override
  Future<List<Incident>> fetchMyIncidents() async {
    loads++;
    return [];
  }

  @override
  Future<void> updateMyIncident(
    String id,
    String fromStatus,
    Map<String, dynamic> values,
  ) async {
    if (changed) throw IncidentAlreadyChangedException();
    updates.add({'id': id, 'from': fromStatus, ...values});
  }

  @override
  Future<void> deleteMyIncident(String id) async {
    if (changed) throw IncidentAlreadyChangedException();
    deleted.add(id);
  }
}

Incident ticket(String status) => Incident(
  id: 't1',
  code: 'CC-20261214-0001',
  category: 'eau',
  status: status,
);

void main() {
  late FakeActionsRepository repo;
  late MyIncidentsProvider provider;

  setUp(() {
    repo = FakeActionsRepository();
    provider = MyIncidentsProvider(repo);
  });

  group('clôturer', () {
    test('résolu → clôturé (confirmation)', () async {
      expect(await provider.close(ticket('resolu')), isNull);
      expect(repo.updates.single['status'], 'cloture');
      expect(repo.updates.single['from'], 'resolu');
      expect(repo.loads, 1); // liste rechargée
    });

    test('ticket ouvert signalé par erreur → clôturé', () async {
      for (final s in ['soumis', 'valide', 'assigne', 'en_cours']) {
        expect(await provider.close(ticket(s)), isNull, reason: s);
      }
      expect(repo.updates.length, 4);
    });

    test('clôturé ou rejeté : refusé sans appel réseau', () async {
      expect(await provider.close(ticket('cloture')), isNotNull);
      expect(await provider.close(ticket('rejete')), isNotNull);
      expect(repo.updates, isEmpty);
    });
  });

  group('modifier', () {
    test('envoie description, urgence et anonymat', () async {
      final error = await provider.edit(
        ticket('en_cours'),
        description: '  Fuite plus grosse  ',
        urgency: 'haute',
        isAnonymous: true,
      );
      expect(error, isNull);
      final u = repo.updates.single;
      expect(u['description'], 'Fuite plus grosse');
      expect(u['urgency'], 'haute');
      expect(u['is_anonymous'], true);
      expect(u.containsKey('status'), false);
    });

    test('description vide → null', () async {
      await provider.edit(
        ticket('soumis'),
        description: '   ',
        urgency: 'normale',
        isAnonymous: false,
      );
      expect(repo.updates.single['description'], isNull);
    });

    test('description trop longue : refusée', () async {
      final error = await provider.edit(
        ticket('soumis'),
        description: 'a' * 501,
        urgency: 'normale',
        isAnonymous: false,
      );
      expect(error, isNotNull);
      expect(repo.updates, isEmpty);
    });

    test('ticket rejeté : non modifiable', () async {
      final error = await provider.edit(
        ticket('rejete'),
        description: 'x',
        urgency: 'normale',
        isAnonymous: false,
      );
      expect(error, isNotNull);
      expect(repo.updates, isEmpty);
    });
  });

  group('supprimer', () {
    test('soumis ou validé : supprimé', () async {
      expect(await provider.delete(ticket('soumis')), isNull);
      expect(await provider.delete(ticket('valide')), isNull);
      expect(repo.deleted, ['t1', 't1']);
    });

    test('assigné ou plus loin : refusé', () async {
      for (final s in ['assigne', 'en_cours', 'resolu', 'cloture', 'rejete']) {
        expect(await provider.delete(ticket(s)), isNotNull, reason: s);
      }
      expect(repo.deleted, isEmpty);
    });
  });

  test('ticket changé entre-temps : message et saving remis à false', () async {
    repo.changed = true;
    final error = await provider.close(ticket('resolu'));
    expect(error, 'Ce ticket vient de changer. Actualisez la liste.');
    expect(provider.saving, false);
  });

  group('CitizenIncidentScreen : boutons selon le statut', () {
    Future<void> show(WidgetTester tester, String status) {
      return tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: provider,
            child: CitizenIncidentScreen(incident: ticket(status)),
          ),
        ),
      );
    }

    testWidgets('soumis : clôturer, modifier, supprimer', (tester) async {
      await show(tester, 'soumis');
      expect(find.text('Clôturer : signalé par erreur'), findsOneWidget);
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
      expect(find.text('Confirmer la résolution'), findsNothing);
    });

    testWidgets('en cours : pas de suppression', (tester) async {
      await show(tester, 'en_cours');
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsNothing);
    });

    testWidgets('résolu : confirmer la résolution', (tester) async {
      await show(tester, 'resolu');
      expect(find.text('Confirmer la résolution'), findsOneWidget);
      expect(find.text('Clôturer : signalé par erreur'), findsNothing);
    });

    testWidgets('clôturé : aucun bouton', (tester) async {
      await show(tester, 'cloture');
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Confirmer la résolution'), findsNothing);
    });
  });
}
