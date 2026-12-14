// StatusTracker : décide si un changement reçu de Supabase Realtime mérite
// une notification, et prépare le texte en français.
// Dart pur (pas de Flutter, pas de Supabase) : facile à tester.
//
// Pourquoi retenir les statuts ? Realtime envoie TOUTE modification du ticket
// (ex : un autre citoyen appuie « Moi aussi »). On ne notifie que si le
// STATUT a vraiment changé par rapport au dernier statut connu.
import '../../incidents/domain/status_rules.dart';

// Texte d'une notification.
class StatusNotification {
  final String title;
  final String body;

  const StatusNotification(this.title, this.body);
}

class StatusTracker {
  final String userId;

  // Dernier statut connu de chaque ticket du citoyen (clé = id du ticket).
  final Map<String, String> _statuses = {};

  StatusTracker(this.userId);

  // Mémorise les statuts actuels des tickets (au démarrage de l'écoute).
  void remember(Map<String, String> statuses) => _statuses.addAll(statuses);

  // Appelé à chaque UPDATE reçu. Renvoie la notification à afficher, ou null.
  StatusNotification? onUpdate(Map<String, dynamic> record) {
    final id = record['id'] as String?;
    final status = record['status'] as String?;
    if (id == null || status == null) return null;
    if (record['reporter_id'] != userId) return null; // pas mon ticket

    final previous = _statuses[id];
    _statuses[id] = status;

    if (previous == status) return null; // statut inchangé
    // Ticket inconnu (créé après le démarrage) encore « soumis » : rien à dire.
    if (previous == null && status == StatusRules.soumis) return null;

    final code = (record['code'] as String?) ?? 'votre ticket';
    final body = message(status, record['reject_reason'] as String?);
    if (body == null) return null;
    return StatusNotification('Signalement $code', body);
  }

  // Phrase affichée pour chaque nouveau statut (null = pas de notification).
  static String? message(String status, String? rejectReason) {
    switch (status) {
      case StatusRules.valide:
        return 'Votre signalement a été validé par la commune.';
      case StatusRules.assigne:
        return 'Votre signalement a été confié à un agent.';
      case StatusRules.enCours:
        return 'Un agent est en train de traiter le problème.';
      case StatusRules.resolu:
        return 'Le problème est résolu. Ouvrez l\'app pour confirmer.';
      case StatusRules.cloture:
        return 'Votre signalement est clôturé. Merci !';
      case StatusRules.rejete:
        final reason = rejectReason == null
            ? ''
            : ' Motif : ${StatusRules.rejectReasonLabel(rejectReason)}.';
        return 'Votre signalement a été rejeté.$reason';
      default:
        return null;
    }
  }
}
