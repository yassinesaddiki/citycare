// MapProvider (ChangeNotifier) : charge les tickets ouverts pour la carte.
// error contient un message français (ou null).
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../incidents/domain/incident.dart';
import '../data/map_repository.dart';
import '../domain/map_rules.dart';

class MapProvider extends ChangeNotifier {
  final MapRepository _repository;

  MapProvider(this._repository);

  bool loading = false;
  String? error;
  List<Incident> incidents = []; // déjà filtrés : ouverts avec position

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final all = await _repository.fetchOpenIncidents();
      incidents = MapRules.visibleIncidents(all);
    } on SocketException {
      error = 'Pas de connexion internet.';
    } on PostgrestException {
      error = 'Impossible de charger la carte. Réessayez.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    loading = false;
    notifyListeners();
  }
}
