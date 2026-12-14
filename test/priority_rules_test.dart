// Tests des règles de priorité (PriorityRules) : priorité suggérée,
// bornes basse/critique, sous-catégories.
import 'package:citycare/features/incidents/domain/priority_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('priorité suggérée', () {
    test('urgence normale : priorité de la catégorie', () {
      expect(PriorityRules.suggested('eclairage', 'normale'), 'moyenne');
      expect(PriorityRules.suggested('eau', 'normale'), 'haute');
      expect(PriorityRules.suggested('dechets', 'normale'), 'basse');
    });

    test('urgente : +1 niveau', () {
      expect(PriorityRules.suggested('eclairage', 'haute'), 'haute');
      expect(PriorityRules.suggested('eau', 'haute'), 'critique');
    });

    test('faible : −1 niveau', () {
      expect(PriorityRules.suggested('voirie', 'faible'), 'basse');
      expect(PriorityRules.suggested('signalisation', 'faible'), 'moyenne');
    });

    test('bornée entre basse et critique', () {
      expect(PriorityRules.suggested('dechets', 'faible'), 'basse');
      expect(PriorityRules.suggested('eau', 'haute'), 'critique');
    });

    test('catégorie inconnue : comme « basse »', () {
      expect(PriorityRules.suggested('inconnue', 'normale'), 'basse');
    });

    test('chaque catégorie a une priorité par défaut', () {
      for (final c in PriorityRules.subcategories.keys) {
        expect(PriorityRules.categoryDefault[c], isNotNull, reason: c);
      }
    });
  });

  group('sous-catégories', () {
    test('valide seulement si elle appartient à la catégorie', () {
      expect(PriorityRules.isValidSubcategory('voirie', 'Nid-de-poule'), true);
      expect(PriorityRules.isValidSubcategory('eau', 'Nid-de-poule'), false);
      expect(PriorityRules.isValidSubcategory('voirie', null), false);
    });

    test('chaque catégorie a au moins une sous-catégorie', () {
      for (final list in PriorityRules.subcategories.values) {
        expect(list, isNotEmpty);
      }
    });
  });

  test('niveaux et libellés', () {
    expect(PriorityRules.isValidLevel('critique'), true);
    expect(PriorityRules.isValidLevel('urgente'), false);
    expect(PriorityRules.isValidLevel(null), false);
    expect(PriorityRules.label('critique'), 'Critique');
  });
}
