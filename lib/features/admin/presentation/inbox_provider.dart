// InboxProvider (ChangeNotifier) : boîte de réception de l'admin.
// Un onglet = un statut (soumis, valide, assigne).
// Chaque action (valider, rejeter, assigner) est d'abord vérifiée par
// StatusRules : si la règle refuse, on n'envoie rien à Supabase.
// Après chaque action réussie, les notifications sont insérées
// (NotificationRules). Les méthodes renvoient null si tout va bien,
// sinon un message français.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../../incidents/data/incident_repository.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/priority_rules.dart';
import '../../incidents/domain/status_rules.dart';
import '../../notifications/data/notification_repository.dart';
import '../../notifications/domain/notification_rules.dart';
import '../data/admin_repository.dart';

class InboxProvider extends ChangeNotifier {
  // Onglets de la boîte de réception.
  static const List<String> tabs = [
    StatusRules.soumis,
    StatusRules.valide,
    StatusRules.assigne,
  ];

  final AdminRepository _repository;
  final NotificationRepository _notifications;

  InboxProvider(this._repository, {NotificationRepository? notifications})
    : _notifications = notifications ?? NotificationRepository();

  String tab = StatusRules.soumis;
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
      incidents = await _repository.fetchIncidentsByStatus(tab);
    } catch (e) {
      error = _message(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<List<Profile>> fetchAgents() => _repository.fetchAgents();

  // Valider exige une sous-catégorie de la catégorie du ticket et une
  // priorité finale (PriorityRules). Sinon rien n'est envoyé.
  Future<String?> validate(
    Incident incident, {
    required String? subcategory,
    required String? priority,
  }) {
    if (!PriorityRules.isValidSubcategory(incident.category, subcategory)) {
      return Future.value('Choisissez une sous-catégorie.');
    }
    if (!PriorityRules.isValidLevel(priority)) {
      return Future.value('Choisissez une priorité.');
    }
    return _changeStatus(incident, StatusRules.valide, {
      'subcategory': subcategory,
      'priority': priority,
    });
  }

  Future<String?> reject(Incident incident, String? reason) {
    if (reason == null || !StatusRules.rejectReasons.contains(reason)) {
      return Future.value('Choisissez un motif de rejet.');
    }
    return _changeStatus(incident, StatusRules.rejete, {
      'reject_reason': reason,
    });
  }

  Future<String?> assign(Incident incident, String agentId) {
    return _changeStatus(incident, StatusRules.assigne, {'agent_id': agentId});
  }

  // Passage commun à toutes les actions.
  Future<String?> _changeStatus(
    Incident incident,
    String to,
    Map<String, dynamic> values,
  ) async {
    if (!StatusRules.canTransition(incident.status, to, Profile.admin)) {
      return 'Action impossible pour ce ticket.';
    }
    if (StatusRules.requiresRejectReason(to) &&
        values['reject_reason'] == null) {
      return 'Choisissez un motif de rejet.';
    }

    saving = true;
    notifyListeners();
    String? result;
    try {
      await _repository.updateIncident(incident.id!, incident.status, {
        'status': to,
        ...values,
      });
      await _notify(incident, to, values);
      // Le ticket change d'onglet : on le retire de la liste affichée.
      // (Une réassignation le laisse dans « Assignés ».)
      if (to != tab) incidents.removeWhere((i) => i.id == incident.id);
    } catch (e) {
      result = _message(e);
    }
    saving = false;
    notifyListeners();
    return result;
  }

  // Notifications du changement (auteur, agent assigné). Un échec ici
  // n'annule pas l'action : le statut est déjà enregistré.
  Future<void> _notify(
    Incident incident,
    String to,
    Map<String, dynamic> values,
  ) async {
    try {
      await _notifications.insertAll(
        NotificationRules.forStatusChange(
          incident,
          to,
          rejectReason: values['reject_reason'] as String?,
          agentId: values['agent_id'] as String?,
        ),
      );
    } catch (_) {}
  }

  static String _message(Object e) {
    if (e is SocketException) return 'Pas de connexion internet.';
    if (e is IncidentAlreadyChangedException) {
      return 'Ce ticket a déjà été traité. Actualisez la liste.';
    }
    if (e is PostgrestException) {
      return 'Action refusée par le serveur. Réessayez.';
    }
    return 'Une erreur est survenue. Réessayez.';
  }
}
