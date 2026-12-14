// Règles de la carte publique : quels tickets afficher.
// On ne montre que les tickets OUVERTS qui ont des coordonnées GPS
// (un ticket avec une adresse saisie à la main n'a pas de position).
// Dart pur : facile à tester.
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';

class MapRules {
  // Centre de la carte au démarrage : Oujda.
  static const double oujdaLatitude = 34.6814;
  static const double oujdaLongitude = -1.9086;
  static const double initialZoom = 13;

  // Tickets à placer sur la carte.
  static List<Incident> visibleIncidents(List<Incident> incidents) {
    return [
      for (final i in incidents)
        if (StatusRules.isOpen(i.status) &&
            i.latitude != null &&
            i.longitude != null)
          i,
    ];
  }
}
