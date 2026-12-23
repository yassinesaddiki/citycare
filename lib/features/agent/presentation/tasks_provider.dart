// TasksProvider (ChangeNotifier) : « Mes tâches » de l'agent.
// Un onglet = un statut (assigne = À faire, en_cours = En cours).
// Chaque action (démarrer, résoudre) est d'abord vérifiée par StatusRules :
// si la règle refuse, on n'envoie rien à Supabase.
// Les méthodes renvoient null si tout va bien, sinon un message français.
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../../incidents/data/incident_repository.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';
import '../../notifications/data/notification_repository.dart';
import '../../notifications/domain/notification_rules.dart';
import '../data/agent_repository.dart';

class TasksProvider extends ChangeNotifier {
  // Onglets de « Mes tâches ».
  static const List<String> tabs = [StatusRules.assigne, StatusRules.enCours];

  final AgentRepository _repository;
  final NotificationRepository _notifications;

  TasksProvider(this._repository, {NotificationRepository? notifications})
    : _notifications = notifications ?? NotificationRepository();

  String tab = StatusRules.assigne;
  List<Incident> incidents = [];
  bool loading = false;
  bool saving = false;
  String? error;

  void setTab(String value) {
    tab = value;
    incidents = [];
    load();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      incidents = await _repository.fetchMyTasks(tab);
    } catch (e) {
      error = _message(e);
    }
    loading = false;
    notifyListeners();
  }

  // Auteur du ticket (pour le bouton « Appeler »). null si inconnu ou caché.
  Future<Profile?> fetchReporter(Incident incident) async {
    if (incident.isAnonymous || incident.reporterId == null) return null;
    try {
      return await _repository.fetchReporter(incident.reporterId!);
    } catch (_) {
      return null; // pas de bouton « Appeler », le reste fonctionne
    }
  }

  // assigne → en_cours
  Future<String?> start(Incident incident) {
    return _changeStatus(incident, StatusRules.enCours, null);
  }

  // en_cours → resolu, avec la photo « après » obligatoire.
  Future<String?> resolve(Incident incident, XFile? afterPhoto) {
    return _changeStatus(incident, StatusRules.resolu, afterPhoto);
  }

  // Passage commun aux deux actions.
  Future<String?> _changeStatus(
    Incident incident,
    String to,
    XFile? afterPhoto,
  ) async {
    if (!StatusRules.canTransition(incident.status, to, Profile.agent)) {
      return 'Action impossible pour ce ticket.';
    }
    if (StatusRules.requiresAfterPhoto(to) && afterPhoto == null) {
      return 'Prenez une photo « après » pour résoudre le ticket.';
    }

    saving = true;
    notifyListeners();
    String? result;
    try {
      final values = <String, dynamic>{'status': to};
      if (afterPhoto != null) {
        // D'abord la photo, puis le statut : jamais « résolu » sans photo.
        values['after_photo_url'] = await _repository.uploadAfterPhoto(
          incident.code,
          afterPhoto,
        );
      }
      await _repository.updateIncident(incident.id!, incident.status, values);
      // Prévenir l'auteur (un échec n'annule pas l'action déjà enregistrée).
      try {
        await _notifications.insertAll(
          NotificationRules.forStatusChange(incident, to),
        );
      } catch (_) {}
      // Le ticket change d'onglet : on le retire de la liste affichée.
      incidents.removeWhere((i) => i.id == incident.id);
    } catch (e) {
      result = _message(e);
    }
    saving = false;
    notifyListeners();
    return result;
  }

  static String _message(Object e) {
    if (e is SocketException) return 'Pas de connexion internet.';
    if (e is IncidentAlreadyChangedException) {
      return 'Ce ticket a déjà changé. Actualisez la liste.';
    }
    if (e is StorageException) {
      return 'Impossible d\'envoyer la photo. Réessayez.';
    }
    if (e is PostgrestException) {
      return 'Action refusée par le serveur. Réessayez.';
    }
    return 'Une erreur est survenue. Réessayez.';
  }
}
