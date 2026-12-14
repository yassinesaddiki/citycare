// Tests de « Mes signalements » : chargement de la liste (faux repository)
// et affichage du détail avec la frise des statuts.
import 'dart:io';

import 'package:citycare/features/incidents/data/incident_repository.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/incidents/presentation/incident_detail_screen.dart';
import 'package:citycare/features/incidents/presentation/my_incidents_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Faux repository : renvoie une liste fixe, ou lève une erreur.
class FakeListRepository extends IncidentRepository {
  final List<Incident> items;
  final Object? failure;

  FakeListRepository(this.items, {this.failure});

  @override
  Future<List<Incident>> fetchMyIncidents() async {
    if (failure != null) throw failure!;
    return items;
  }
}

void main() {
  const ticket = Incident(
    code: 'CC-20261213-4821',
    category: 'eau',
    status: 'assigne',
    address: 'Bd Mohammed V',
    description: 'Fuite devant l\'école',
  );

  group('MyIncidentsProvider', () {
    test('charge les tickets', () async {
      final provider = MyIncidentsProvider(FakeListRepository([ticket]));
      await provider.load();
      expect(provider.incidents.single.code, 'CC-20261213-4821');
      expect(provider.error, isNull);
      expect(provider.loading, false);
    });

    test('sans réseau : message français', () async {
      final provider = MyIncidentsProvider(
        FakeListRepository([], failure: const SocketException('off')),
      );
      await provider.load();
      expect(provider.error, 'Pas de connexion internet.');
      expect(provider.loading, false);
    });
  });

  group('IncidentDetailScreen', () {
    Future<void> show(WidgetTester tester, Incident incident) {
      return tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: IncidentDetailScreen(incident: incident),
        ),
      );
    }

    testWidgets('affiche les infos et toute la frise', (tester) async {
      await show(tester, ticket);
      expect(find.text('Bd Mohammed V'), findsOneWidget);
      expect(find.text('Fuite devant l\'école'), findsOneWidget);
      // « Assigné » apparaît dans le StatusChip et dans la frise.
      expect(find.text('Assigné'), findsNWidgets(2));
      await tester.scrollUntilVisible(
        find.text('Clôturé'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Clôturé'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    });

    testWidgets('ticket rejeté : motif et frise courte', (tester) async {
      await show(
        tester,
        const Incident(
          code: 'CC-20261213-0001',
          category: 'voirie',
          status: 'rejete',
          latitude: 34.68123,
          longitude: -1.90876,
          rejectReason: 'doublon',
        ),
      );
      expect(find.text('34.68123, -1.90876'), findsOneWidget);
      expect(find.text('Doublon'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Suivi'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Validé'), findsNothing);
    });
  });
}
