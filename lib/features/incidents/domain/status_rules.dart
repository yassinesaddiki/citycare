// Règles de statut d'un ticket : SEUL endroit du code qui décide
// quel changement de statut est permis, et pour quel rôle.
// Dart pur (pas de Flutter, pas de Supabase) : facile à tester.
//
// Cycle normal : soumis → valide → assigne → en_cours → resolu → cloture
// rejete (motif obligatoire) depuis soumis ou valide.
import '../../auth/domain/profile.dart';

class StatusRules {
  static const String soumis = 'soumis';
  static const String valide = 'valide';
  static const String assigne = 'assigne';
  static const String enCours = 'en_cours';
  static const String resolu = 'resolu';
  static const String cloture = 'cloture';
  static const String rejete = 'rejete';

  // Étapes du cycle normal, dans l'ordre (utilisé par la frise).
  static const List<String> mainFlow = [
    soumis,
    valide,
    assigne,
    enCours,
    resolu,
    cloture,
  ];

  // Ticket « ouvert » : pas encore résolu, ni clôturé, ni rejeté.
  static const List<String> openStatuses = [soumis, valide, assigne, enCours];

  // Transitions autorisées : statut actuel → statut cible → rôles permis.
  // Le citoyen (auteur) peut clôturer un ticket ouvert « signalé par erreur »
  // et confirme la résolution (resolu → cloture).
  static const Map<String, Map<String, List<String>>> _transitions = {
    soumis: {
      valide: [Profile.admin],
      rejete: [Profile.admin],
      cloture: [Profile.citoyen],
    },
    valide: {
      assigne: [Profile.admin],
      rejete: [Profile.admin],
      cloture: [Profile.citoyen],
    },
    assigne: {
      assigne: [Profile.admin], // réassignation à un autre agent
      enCours: [Profile.agent],
      cloture: [Profile.citoyen],
    },
    enCours: {
      resolu: [Profile.agent],
      cloture: [Profile.citoyen],
    },
    resolu: {
      cloture: [Profile.citoyen],
    },
    // cloture et rejete : définitifs, aucune transition.
  };

  // Le rôle [role] peut-il passer un ticket de [from] à [to] ?
  static bool canTransition(String from, String to, String role) {
    final roles = _transitions[from]?[to];
    return roles != null && roles.contains(role);
  }

  // Statuts que le rôle peut choisir depuis [from] (pour afficher les boutons).
  static List<String> nextStatuses(String from, String role) {
    final targets = _transitions[from] ?? {};
    return [
      for (final entry in targets.entries)
        if (entry.value.contains(role)) entry.key,
    ];
  }

  static bool isOpen(String status) => openStatuses.contains(status);

  static bool isFinal(String status) => status == cloture || status == rejete;

  // Rejeter exige un motif.
  static bool requiresRejectReason(String to) => to == rejete;

  // Passer à « résolu » exige une photo « après » de l'agent.
  static bool requiresAfterPhoto(String to) => to == resolu;

  // Le citoyen modifie son ticket tant qu'il n'est ni clôturé ni rejeté.
  static bool citizenCanEdit(String status) => !isFinal(status);

  // Le citoyen supprime son ticket seulement avant l'assignation.
  static bool citizenCanDelete(String status) =>
      status == soumis || status == valide;

  // Motifs de rejet (valeurs stockées dans incidents.reject_reason).
  static const List<String> rejectReasons = [
    'doublon',
    'hors_competence',
    'infos_insuffisantes',
    'abusif',
  ];

  // Libellé français d'un motif de rejet.
  static String rejectReasonLabel(String reason) {
    switch (reason) {
      case 'doublon':
        return 'Doublon';
      case 'hors_competence':
        return 'Hors compétence';
      case 'infos_insuffisantes':
        return 'Informations insuffisantes';
      case 'abusif':
        return 'Signalement abusif';
      default:
        return reason;
    }
  }
}
