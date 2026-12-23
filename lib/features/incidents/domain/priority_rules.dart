// Règles de priorité et sous-catégories d'un ticket.
// Priorité suggérée = priorité par défaut de la catégorie,
//   +1 niveau si l'urgence ressentie est « haute » (Urgente),
//   −1 niveau si elle est « faible », bornée entre basse et critique.
// L'admin confirme ou change cette suggestion à la validation,
// et choisit la sous-catégorie (obligatoire).
// Dart pur : facile à tester.
import 'incident.dart';

class PriorityRules {
  // Les 4 niveaux, du plus faible au plus fort (valeurs stockées en base).
  static const String basse = 'basse';
  static const String moyenne = 'moyenne';
  static const String haute = 'haute';
  static const String critique = 'critique';
  static const List<String> levels = [basse, moyenne, haute, critique];

  // Priorité par défaut de chaque catégorie.
  static const Map<String, String> categoryDefault = {
    'eclairage': moyenne,
    'eau': haute,
    'voirie': moyenne,
    'dechets': basse, // Propreté
    'signalisation': haute,
    'espaces_verts': moyenne,
    'autre': basse,
  };

  // Sous-catégories de chaque catégorie (choisies par l'admin).
  static const Map<String, List<String>> subcategories = {
    'eclairage': [
      'Lampadaire éteint',
      'Lampadaire qui clignote',
      'Poteau endommagé',
      'Câble apparent',
    ],
    'eau': [
      'Fuite d\'eau',
      'Canalisation cassée',
      'Égout bouché',
      'Regard ouvert ou cassé',
    ],
    'voirie': ['Nid-de-poule', 'Trottoir dégradé', 'Chaussée affaissée'],
    'dechets': ['Dépôt sauvage', 'Conteneur plein', 'Conteneur cassé'],
    'signalisation': [
      'Feu tricolore en panne',
      'Panneau tombé',
      'Marquage effacé',
    ],
    'espaces_verts': ['Arbre tombé ou dangereux', 'Espace vert dégradé'],
    'autre': ['Autre problème'],
  };

  // Priorité suggérée pour une catégorie et une urgence ressentie.
  static String suggested(String category, String urgency) {
    var index = levels.indexOf(categoryDefault[category] ?? basse);
    if (urgency == Incident.haute) index++;
    if (urgency == Incident.faible) index--;
    return levels[index.clamp(0, levels.length - 1)];
  }

  static List<String> subcategoriesFor(String category) =>
      subcategories[category] ?? subcategories['autre']!;

  static bool isValidSubcategory(String category, String? subcategory) =>
      subcategory != null && subcategoriesFor(category).contains(subcategory);

  static bool isValidLevel(String? priority) => levels.contains(priority);

  // Libellé français d'une priorité.
  static String label(String priority) {
    switch (priority) {
      case basse:
        return 'Basse';
      case moyenne:
        return 'Moyenne';
      case haute:
        return 'Haute';
      case critique:
        return 'Critique';
      default:
        return priority;
    }
  }
}
