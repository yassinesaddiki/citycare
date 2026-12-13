// CategoryIcon : icône ronde et colorée pour une catégorie d'incident.
// Catégories : eclairage, eau, voirie, dechets, signalisation, espaces_verts, autre.
import 'package:material_ui/material_ui.dart';

class CategoryIcon extends StatelessWidget {
  final String category;
  final double size;

  const CategoryIcon({super.key, required this.category, this.size = 40});

  // Liste des catégories (utile pour un formulaire ou des filtres).
  static const List<String> all = [
    'eclairage',
    'eau',
    'voirie',
    'dechets',
    'signalisation',
    'espaces_verts',
    'autre',
  ];

  // Libellé en français.
  static String label(String category) {
    switch (category) {
      case 'eclairage':
        return 'Éclairage';
      case 'eau':
        return 'Eau';
      case 'voirie':
        return 'Voirie';
      case 'dechets':
        return 'Déchets';
      case 'signalisation':
        return 'Signalisation';
      case 'espaces_verts':
        return 'Espaces verts';
      default:
        return 'Autre';
    }
  }

  // Icône Material pour chaque catégorie.
  static IconData icon(String category) {
    switch (category) {
      case 'eclairage':
        return Icons.lightbulb;
      case 'eau':
        return Icons.water_drop;
      case 'voirie':
        return Icons.add_road;
      case 'dechets':
        return Icons.delete;
      case 'signalisation':
        return Icons.traffic;
      case 'espaces_verts':
        return Icons.park;
      default:
        return Icons.more_horiz;
    }
  }

  // Couleur pour chaque catégorie (réutilisable sur la carte).
  static Color color(String category) {
    switch (category) {
      case 'eclairage':
        return Colors.amber.shade700;
      case 'eau':
        return Colors.blue;
      case 'voirie':
        return Colors.brown;
      case 'dechets':
        return Colors.green.shade700;
      case 'signalisation':
        return Colors.red;
      case 'espaces_verts':
        return Colors.lightGreen.shade700;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = color(category);
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: c.withValues(alpha: 0.15),
      child: Icon(icon(category), color: c, size: size * 0.55),
    );
  }
}
