// StatusChip : petite pastille colorée qui affiche le statut d'un incident.
// Une couleur par statut. Les RÈGLES de transition ne sont pas ici
// (elles iront dans features/incidents/domain/status_rules.dart).
import 'package:material_ui/material_ui.dart';

class StatusChip extends StatelessWidget {
  final String status; // ex : 'soumis', 'en_cours', 'rejete'

  const StatusChip({super.key, required this.status});

  // Libellé en français pour chaque statut.
  static String label(String status) {
    switch (status) {
      case 'soumis':
        return 'Soumis';
      case 'valide':
        return 'Validé';
      case 'assigne':
        return 'Assigné';
      case 'en_cours':
        return 'En cours';
      case 'resolu':
        return 'Résolu';
      case 'cloture':
        return 'Clôturé';
      case 'rejete':
        return 'Rejeté';
      default:
        return status;
    }
  }

  // Couleur associée à chaque statut.
  static Color color(String status) {
    switch (status) {
      case 'soumis':
        return Colors.blueGrey;
      case 'valide':
        return Colors.blue;
      case 'assigne':
        return Colors.indigo;
      case 'en_cours':
        return Colors.orange;
      case 'resolu':
        return Colors.green;
      case 'cloture':
        return Colors.teal;
      case 'rejete':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c),
      ),
      child: Text(
        label(status),
        style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
