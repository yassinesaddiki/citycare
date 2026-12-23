// DashboardStats : chiffres du tableau de bord de l'analyste, calculés
// en Dart à partir de la liste des tickets (pas de SQL d'agrégation).
// Dart pur : facile à tester.
import '../../incidents/domain/deadline_rules.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';

class DashboardStats {
  final int total;
  final int open; // soumis, valide, assigne, en_cours
  final int late; // ouverts dont l'échéance est dépassée
  final int resolved; // resolu ou cloture
  final Map<String, int> byCategory; // seulement les catégories présentes
  final Map<String, int> byStatus; // les 7 statuts, même à 0

  const DashboardStats({
    required this.total,
    required this.open,
    required this.late,
    required this.resolved,
    required this.byCategory,
    required this.byStatus,
  });

  // Ordre d'affichage des statuts dans le graphique en barres.
  static const List<String> statusOrder = [
    ...StatusRules.mainFlow,
    StatusRules.rejete,
  ];

  factory DashboardStats.compute(List<Incident> incidents, DateTime now) {
    final byCategory = <String, int>{};
    final byStatus = {for (final s in statusOrder) s: 0};
    var open = 0;
    var late = 0;
    var resolved = 0;

    for (final i in incidents) {
      byCategory[i.category] = (byCategory[i.category] ?? 0) + 1;
      byStatus[i.status] = (byStatus[i.status] ?? 0) + 1;
      if (StatusRules.isOpen(i.status)) open++;
      if (DeadlineRules.isLate(i, now)) late++;
      if (i.status == StatusRules.resolu || i.status == StatusRules.cloture) {
        resolved++;
      }
    }

    return DashboardStats(
      total: incidents.length,
      open: open,
      late: late,
      resolved: resolved,
      byCategory: byCategory,
      byStatus: byStatus,
    );
  }
}
