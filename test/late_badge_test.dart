// Tests du badge rouge « En retard » : sur la carte d'un ticket
// (IncidentCard) et dans le détail (ligne Échéance).
import 'package:citycare/core/widgets/incident_card.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/incidents/presentation/incident_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

// Ticket « eau » (délai 24 h) créé il y a [hoursAgo] heures.
Incident ticket(String status, int hoursAgo) => Incident(
  code: 'CC-20261214-0001',
  category: 'eau',
  status: status,
  createdAt: DateTime.now().subtract(Duration(hours: hoursAgo)),
);

void main() {
  testWidgets('IncidentCard : badge si isLate', (tester) async {
    await tester.pumpWidget(
      wrap(
        const IncidentCard(
          code: 'C',
          category: 'eau',
          status: 'soumis',
          isLate: true,
        ),
      ),
    );
    expect(find.text('En retard'), findsOneWidget);
  });

  testWidgets('IncidentCard : pas de badge par défaut', (tester) async {
    await tester.pumpWidget(
      wrap(const IncidentCard(code: 'C', category: 'eau', status: 'soumis')),
    );
    expect(find.text('En retard'), findsNothing);
  });

  testWidgets('détail : ticket ouvert après l\'échéance → badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: IncidentDetailScreen(incident: ticket('en_cours', 30))),
    );
    expect(find.text('Échéance'), findsOneWidget);
    expect(find.text('En retard'), findsOneWidget);
  });

  testWidgets('détail : avant l\'échéance → échéance sans badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: IncidentDetailScreen(incident: ticket('soumis', 2))),
    );
    expect(find.text('Échéance'), findsOneWidget);
    expect(find.text('En retard'), findsNothing);
  });

  testWidgets('détail : ticket résolu → pas d\'échéance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: IncidentDetailScreen(incident: ticket('resolu', 30))),
    );
    expect(find.text('Échéance'), findsNothing);
    expect(find.text('En retard'), findsNothing);
  });
}
