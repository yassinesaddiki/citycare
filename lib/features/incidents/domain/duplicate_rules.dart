// Règles de détection des doublons : un nouveau signalement est un doublon
// possible d'un ticket existant si celui-ci est OUVERT, de la MÊME catégorie
// et à 50 m ou moins. On ne propose jamais au citoyen son propre ticket.
// Dart pur (pas de Flutter, pas de Supabase) : facile à tester.
import 'package:geolocator/geolocator.dart';

import 'incident.dart';
import 'status_rules.dart';

// Un ticket proche trouvé, avec sa distance en mètres (affichée au citoyen).
class DuplicateMatch {
  final Incident incident;
  final double distance;

  const DuplicateMatch(this.incident, this.distance);
}

class DuplicateRules {
  // Rayon de recherche en mètres.
  static const double radiusMeters = 50;

  // Marge en degrés pour la requête Supabase (≈ 110 m) : on ne télécharge
  // que les tickets autour de la position, puis on calcule la vraie distance.
  static const double searchMarginDegrees = 0.001;

  // Renvoie le ticket le plus proche qui est un doublon possible,
  // ou null s'il n'y en a aucun.
  static DuplicateMatch? findDuplicate({
    required List<Incident> candidates,
    required String category,
    required double latitude,
    required double longitude,
    String? userId,
  }) {
    DuplicateMatch? best;
    for (final incident in candidates) {
      if (incident.category != category) continue;
      if (!StatusRules.isOpen(incident.status)) continue;
      if (userId != null && incident.reporterId == userId) continue;
      if (incident.latitude == null || incident.longitude == null) continue;

      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        incident.latitude!,
        incident.longitude!,
      );
      if (distance > radiusMeters) continue;
      if (best == null || distance < best.distance) {
        best = DuplicateMatch(incident, distance);
      }
    }
    return best;
  }
}
