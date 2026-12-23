// MyIncidentsProvider (ChangeNotifier) : charge la liste des tickets
// du citoyen connecté, et gère ses actions sur un ticket :
// confirmer la résolution, clôturer (signalé par erreur), modifier, supprimer.
// error contient un message français (ou null). Les actions renvoient
// null si tout va bien, sinon un message à afficher dans une SnackBar.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../data/incident_repository.dart';
import '../domain/incident.dart';
import '../domain/status_rules.dart';

class MyIncidentsProvider extends ChangeNotifier {
  static const int maxDescription = 500;

  final IncidentRepository _repository;

  MyIncidentsProvider(this._repository);

  bool loading = false;
  bool saving = false; // une action est en cours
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

  // Clôture : confirmation de la résolution (resolu) ou ticket ouvert
  // « signalé par erreur ». La règle vient de StatusRules.
  Future<String?> close(Incident incident) {
    if (!StatusRules.canTransition(
      incident.status,
      StatusRules.cloture,
      Profile.citoyen,
    )) {
      return Future.value('Ce ticket ne peut plus être clôturé.');
    }
    return _run(
      () => _repository.updateMyIncident(incident.id!, incident.status, {
        'status': StatusRules.cloture,
      }),
    );
  }

  // Modification : description, urgence, anonymat.
  Future<String?> edit(
    Incident incident, {
    required String description,
    required String urgency,
    required bool isAnonymous,
  }) {
    if (!StatusRules.citizenCanEdit(incident.status)) {
      return Future.value('Ce ticket ne peut plus être modifié.');
    }
    final text = description.trim();
    if (text.length > maxDescription) {
      return Future.value(
        'La description ne doit pas dépasser $maxDescription caractères.',
      );
    }
    return _run(
      () => _repository.updateMyIncident(incident.id!, incident.status, {
        'description': text.isEmpty ? null : text,
        'urgency': urgency,
        'is_anonymous': isAnonymous,
      }),
    );
  }

  // Suppression : seulement à soumis ou valide.
  Future<String?> delete(Incident incident) {
    if (!StatusRules.citizenCanDelete(incident.status)) {
      return Future.value('Ce ticket ne peut plus être supprimé.');
    }
    return _run(() => _repository.deleteMyIncident(incident.id!));
  }

  // Lance une action, traduit les erreurs en français, puis recharge la liste.
  Future<String?> _run(Future<void> Function() action) async {
    saving = true;
    notifyListeners();
    String? message;
    try {
      await action();
    } on IncidentAlreadyChangedException {
      message = 'Ce ticket vient de changer. Actualisez la liste.';
    } on SocketException {
      message = 'Pas de connexion internet.';
    } on PostgrestException {
      message = 'Action refusée. Réessayez.';
    } catch (_) {
      message = 'Une erreur est survenue. Réessayez.';
    }
    saving = false;
    notifyListeners();
    await load(); // la liste reflète le nouvel état (même après une erreur)
    return message;
  }
}
