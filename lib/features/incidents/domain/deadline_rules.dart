// Règles d'échéance : chaque catégorie a un délai cible (en heures).
// Échéance = date de création + délai cible.
// Un ticket OUVERT dont l'échéance est dépassée est « En retard ».
// Dart pur : facile à tester.
import 'incident.dart';
import 'status_rules.dart';

class DeadlineRules {
  // Délai cible par catégorie, en heures.
  static const Map<String, int> targetHours = {
    'eclairage': 72,
    'eau': 24,
    'voirie': 168,
    'dechets': 48, // Propreté
    'signalisation': 48,
    'espaces_verts': 168,
    'autre': 168,
  };

  // Catégorie inconnue : même délai que « Autre ».
  static int hoursFor(String category) => targetHours[category] ?? 168;

  // Échéance du ticket (null si la date de création est inconnue).
  static DateTime? deadline(Incident incident) {
    final created = incident.createdAt;
    if (created == null) return null;
    return created.add(Duration(hours: hoursFor(incident.category)));
  }

  // Le ticket est-il en retard à l'instant [now] ?
  static bool isLate(Incident incident, DateTime now) {
    final due = deadline(incident);
    return due != null &&
        StatusRules.isOpen(incident.status) &&
        now.isAfter(due);
  }
}
