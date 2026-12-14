// Tests de la carte publique : règle d'affichage (MapRules) et MapProvider
// (avec un faux repository, sans Supabase).
import 'dart:io';

import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/map/data/map_repository.dart';
import 'package:citycare/features/map/domain/map_rules.dart';
import 'package:citycare/features/map/presentation/map_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Incident ticket(String code, {String status = 'soumis', bool gps = true}) {
  return Incident(
    code: code,
    category: 'eau',
    status: status,
    latitude: gps ? 34.68 : null,
    longitude: gps ? -1.91 : null,
  );
}

class FakeMapRepository extends MapRepository {
  List<Incident> rows = [];
  bool offline = false;

  @override
  Future<List<Incident>> fetchOpenIncidents() async {
    if (offline) throw const SocketException('hors ligne');
    return rows;
  }
}

void main() {
  group('MapRules.visibleIncidents', () {
    test('garde les tickets ouverts avec position', () {
      final visible = MapRules.visibleIncidents([
        ticket('A', status: 'soumis'),
        ticket('B', status: 'en_cours'),
        ticket('C', status: 'resolu'),
        ticket('D', status: 'cloture'),
        ticket('E', status: 'rejete'),
        ticket('F', gps: false),
      ]);
      expect(visible.map((i) => i.code), ['A', 'B']);
    });

    test('liste vide', () {
      expect(MapRules.visibleIncidents([]), isEmpty);
    });
  });

  group('MapProvider', () {
    test('charge et filtre les tickets', () async {
      final repo = FakeMapRepository()
        ..rows = [ticket('A'), ticket('B', gps: false)];
      final provider = MapProvider(repo);
      await provider.load();
      expect(provider.incidents.map((i) => i.code), ['A']);
      expect(provider.error, isNull);
      expect(provider.loading, false);
    });

    test('sans internet : message en français', () async {
      final provider = MapProvider(FakeMapRepository()..offline = true);
      await provider.load();
      expect(provider.error, 'Pas de connexion internet.');
      expect(provider.loading, false);
    });
  });
}
