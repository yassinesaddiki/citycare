// Tests des widgets partagés (core/widgets).
// On utilise un ThemeData simple (sans Google Fonts) pour ne pas
// télécharger la police pendant les tests.
import 'package:citycare/core/widgets/category_icon.dart';
import 'package:citycare/core/widgets/empty_state.dart';
import 'package:citycare/core/widgets/incident_card.dart';
import 'package:citycare/core/widgets/loading_view.dart';
import 'package:citycare/core/widgets/primary_button.dart';
import 'package:citycare/core/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Place un widget dans une app minimale pour le tester.
Widget wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('StatusChip affiche le libellé français', (tester) async {
    await tester.pumpWidget(wrap(const StatusChip(status: 'en_cours')));
    expect(find.text('En cours'), findsOneWidget);
  });

  test('Chaque catégorie a un libellé', () {
    expect(CategoryIcon.label('espaces_verts'), 'Espaces verts');
    expect(CategoryIcon.label('inconnue'), 'Autre');
  });

  testWidgets('IncidentCard affiche catégorie, code et statut', (tester) async {
    await tester.pumpWidget(wrap(IncidentCard(
      code: 'CC-1',
      category: 'eau',
      status: 'resolu',
      address: 'Oujda',
      createdAt: DateTime(2026, 12, 13, 9, 30),
    )));
    expect(find.text('Eau'), findsOneWidget);
    expect(find.text('CC-1'), findsOneWidget);
    expect(find.text('Résolu'), findsOneWidget);
    expect(find.text('13/12/2026 09:30'), findsOneWidget);
  });

  testWidgets('PrimaryButton en chargement est désactivé', (tester) async {
    var clicks = 0;
    await tester.pumpWidget(wrap(PrimaryButton(
      label: 'Envoyer',
      loading: true,
      onPressed: () => clicks++,
    )));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    expect(clicks, 0);
  });

  testWidgets('EmptyState et LoadingView affichent leur message',
      (tester) async {
    await tester.pumpWidget(wrap(const Column(
      children: [
        Expanded(child: EmptyState(icon: Icons.inbox, message: 'Vide')),
        Expanded(child: LoadingView(message: 'Chargement...')),
      ],
    )));
    expect(find.text('Vide'), findsOneWidget);
    expect(find.text('Chargement...'), findsOneWidget);
  });
}
