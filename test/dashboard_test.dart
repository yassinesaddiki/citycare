// Tests du tableau de bord : échéances (DeadlineRules) et calcul des
// chiffres (DashboardStats), DashboardProvider avec un faux repository.
import 'dart:io';

import 'package:citycare/features/dashboard/data/dashboard_repository.dart';
import 'package:citycare/features/dashboard/domain/dashboard_stats.dart';
import 'package:citycare/features/dashboard/presentation/dashboard_provider.dart';
import 'package:citycare/features/incidents/domain/deadline_rules.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 12, 14, 12);

Incident ticket(String category, String status, {int hoursAgo = 1}) {
  return Incident(
    code: 'C',
    category: category,
    status: status,
    createdAt: now.subtract(Duration(hours: hoursAgo)),
  );
}

void main() {
  providerTests();

  group('DeadlineRules', () {
    test('échéance = création + délai de la catégorie', () {
      final t = ticket('eau', 'soumis', hoursAgo: 0);
      expect(DeadlineRules.deadline(t), now.add(const Duration(hours: 24)));
    });

    test('catégorie inconnue : 168 h', () {
      expect(DeadlineRules.hoursFor('inconnue'), 168);
    });

    test('ticket ouvert après l\'échéance : en retard', () {
      expect(
        DeadlineRules.isLate(ticket('eau', 'en_cours', hoursAgo: 25), now),
        true,
      );
      expect(
        DeadlineRules.isLate(ticket('eau', 'en_cours', hoursAgo: 23), now),
        false,
      );
    });

    test('ticket résolu, clôturé ou rejeté : jamais en retard', () {
      for (final s in ['resolu', 'cloture', 'rejete']) {
        expect(
          DeadlineRules.isLate(ticket('eau', s, hoursAgo: 500), now),
          false,
          reason: s,
        );
      }
    });

    test('sans date de création : pas en retard', () {
      const t = Incident(code: 'C', category: 'eau');
      expect(DeadlineRules.isLate(t, now), false);
    });
  });

  group('DashboardStats', () {
    test('compteurs et répartitions', () {
      final stats = DashboardStats.compute([
        ticket('eau', 'soumis', hoursAgo: 30), // ouvert, en retard
        ticket('eau', 'en_cours'), // ouvert
        ticket('voirie', 'resolu'),
        ticket('voirie', 'cloture'),
        ticket('eclairage', 'rejete'),
      ], now);

      expect(stats.total, 5);
      expect(stats.open, 2);
      expect(stats.late, 1);
      expect(stats.resolved, 2);
      expect(stats.byCategory, {'eau': 2, 'voirie': 2, 'eclairage': 1});
      expect(stats.byStatus['soumis'], 1);
      expect(stats.byStatus['rejete'], 1);
      expect(stats.byStatus['valide'], 0); // statut absent mais affiché
    });

    test('liste vide : tout à zéro', () {
      final stats = DashboardStats.compute([], now);
      expect(stats.total, 0);
      expect(stats.byCategory, isEmpty);
      expect(stats.byStatus.length, 7);
      expect(stats.byStatus.values.every((v) => v == 0), true);
    });
  });
}

// Faux repository : renvoie une liste fixe, ou simule une coupure réseau.
class FakeDashboardRepository extends DashboardRepository {
  List<Incident> rows = [];
  bool offline = false;

  @override
  Future<List<Incident>> fetchAllIncidents() async {
    if (offline) throw const SocketException('hors ligne');
    return rows;
  }
}

void providerTests() {
  group('DashboardProvider', () {
    test('charge les tickets et calcule les chiffres', () async {
      final repo = FakeDashboardRepository()
        ..rows = [ticket('eau', 'soumis'), ticket('voirie', 'resolu')];
      final provider = DashboardProvider(repo);
      await provider.load();
      expect(provider.stats!.total, 2);
      expect(provider.stats!.resolved, 1);
      expect(provider.error, isNull);
      expect(provider.loading, false);
    });

    test('sans internet : message en français, pas de chiffres', () async {
      final provider = DashboardProvider(
        FakeDashboardRepository()..offline = true,
      );
      await provider.load();
      expect(provider.error, 'Pas de connexion internet.');
      expect(provider.stats, isNull);
    });
  });
}
