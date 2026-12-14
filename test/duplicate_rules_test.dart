// Tests des règles de doublons (DuplicateRules) : même catégorie,
// ticket ouvert, 50 m maximum, jamais son propre ticket.
import 'package:citycare/features/incidents/domain/duplicate_rules.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:flutter_test/flutter_test.dart';

// Position de départ (centre d'Oujda). 0.0001° de latitude ≈ 11 m.
const double lat = 34.6814;
const double lng = -1.9086;

Incident ticket({
  String code = 'CC-20261213-0001',
  String category = 'eclairage',
  String status = 'soumis',
  double? latitude = lat,
  double? longitude = lng,
  String reporterId = 'autre',
}) {
  return Incident(
    code: code,
    category: category,
    status: status,
    latitude: latitude,
    longitude: longitude,
    reporterId: reporterId,
  );
}

DuplicateMatch? find(List<Incident> candidates) {
  return DuplicateRules.findDuplicate(
    candidates: candidates,
    category: 'eclairage',
    latitude: lat,
    longitude: lng,
    userId: 'moi',
  );
}

void main() {
  test('ticket ouvert, même catégorie, à ~22 m : doublon', () {
    final match = find([ticket(latitude: lat + 0.0002)]);
    expect(match, isNotNull);
    expect(match!.distance, closeTo(22, 1));
  });

  test('ticket à ~67 m : pas un doublon', () {
    expect(find([ticket(latitude: lat + 0.0006)]), isNull);
  });

  test('autre catégorie : pas un doublon', () {
    expect(find([ticket(category: 'voirie')]), isNull);
  });

  test('ticket résolu, clôturé ou rejeté : pas un doublon', () {
    for (final status in ['resolu', 'cloture', 'rejete']) {
      expect(find([ticket(status: status)]), isNull, reason: status);
    }
  });

  test('tous les statuts ouverts sont proposés', () {
    for (final status in ['soumis', 'valide', 'assigne', 'en_cours']) {
      expect(find([ticket(status: status)]), isNotNull, reason: status);
    }
  });

  test('mon propre ticket n\'est jamais proposé', () {
    expect(find([ticket(reporterId: 'moi')]), isNull);
  });

  test('ticket sans coordonnées (adresse saisie) : ignoré', () {
    expect(find([ticket(latitude: null, longitude: null)]), isNull);
  });

  test('renvoie le ticket le plus proche', () {
    final match = find([
      ticket(code: 'LOIN', latitude: lat + 0.0004),
      ticket(code: 'PROCHE', latitude: lat + 0.0001),
    ]);
    expect(match!.incident.code, 'PROCHE');
  });

  test('liste vide : aucun doublon', () {
    expect(find([]), isNull);
  });
}
