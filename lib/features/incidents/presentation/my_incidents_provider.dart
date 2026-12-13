// MyIncidentsProvider (ChangeNotifier) : charge la liste des tickets
// du citoyen connecté. error contient un message français (ou null).
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/incident_repository.dart';
import '../domain/incident.dart';

class MyIncidentsProvider extends ChangeNotifier {
  final IncidentRepository _repository;

  MyIncidentsProvider(this._repository);

  bool loading = false;
  String? error;
  List<Incident> incidents = [];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      incidents = await _repository.fetchMyIncidents();
    } on SocketException {
      error = 'Pas de connexion internet.';
    } on PostgrestException {
      error = 'Impossible de charger vos signalements. Réessayez.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    loading = false;
    notifyListeners();
  }
}
