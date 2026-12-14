// DashboardProvider (ChangeNotifier) : charge les tickets puis calcule
// les statistiques en Dart (DashboardStats). error = message français ou null.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/dashboard_repository.dart';
import '../domain/dashboard_stats.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository;

  DashboardProvider(this._repository);

  bool loading = false;
  String? error;
  DashboardStats? stats; // null tant que rien n'est chargé

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final incidents = await _repository.fetchAllIncidents();
      stats = DashboardStats.compute(incidents, DateTime.now());
    } on SocketException {
      error = 'Pas de connexion internet.';
    } on PostgrestException {
      error = 'Impossible de charger les statistiques. Réessayez.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    loading = false;
    notifyListeners();
  }
}
