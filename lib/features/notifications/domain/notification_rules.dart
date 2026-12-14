// Règles des notifications : QUI prévenir et avec QUEL texte quand le
// statut d'un ticket change. Dart pur : facile à tester.
//  - l'auteur du ticket est prévenu de chaque nouveau statut ;
//  - l'agent est prévenu quand un ticket lui est assigné (ou réassigné) ;
//  - une réassignation ne prévient pas l'auteur une 2e fois.
import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';
import 'app_notification.dart';

class NotificationRules {
  // Notifications à insérer quand [incident] passe au statut [to].
  // [agentId] : agent choisi lors d'une assignation (sinon celui du ticket).
  static List<AppNotification> forStatusChange(
    Incident incident,
    String to, {
    String? rejectReason,
    String? agentId,
  }) {
    final result = <AppNotification>[];
    final title = 'Signalement ${incident.code}';

    // Réassignation (assigne → assigne) : rien de neuf pour l'auteur.
    final reassign = incident.status == to;
    final reporterText = messageForReporter(to, rejectReason);
    if (incident.reporterId != null && reporterText != null && !reassign) {
      result.add(
        AppNotification(
          userId: incident.reporterId!,
          incidentId: incident.id,
          title: title,
          body: reporterText,
        ),
      );
    }

    final agent = agentId ?? incident.agentId;
    if (to == StatusRules.assigne && agent != null) {
      result.add(
        AppNotification(
          userId: agent,
          incidentId: incident.id,
          title: title,
          body: 'Un nouveau ticket vous a été assigné.',
        ),
      );
    }
    return result;
  }

  // Phrase pour l'auteur selon le nouveau statut (null = pas de notification).
  static String? messageForReporter(String status, String? rejectReason) {
    switch (status) {
      case StatusRules.valide:
        return 'Votre signalement a été validé par la commune.';
      case StatusRules.assigne:
        return 'Votre signalement a été confié à un agent.';
      case StatusRules.enCours:
        return 'Un agent est en train de traiter le problème.';
      case StatusRules.resolu:
        return 'Le problème est résolu. Ouvrez l\'app pour confirmer.';
      case StatusRules.rejete:
        final reason = rejectReason == null
            ? ''
            : ' Motif : ${StatusRules.rejectReasonLabel(rejectReason)}.';
        return 'Votre signalement a été rejeté.$reason';
      default:
        return null; // soumis, cloture (c'est le citoyen qui clôture)
    }
  }
}
