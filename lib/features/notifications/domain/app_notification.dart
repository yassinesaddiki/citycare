// Modèle AppNotification : une ligne de la table "notifications".
// fromMap / toMap sont écrits à la main (pas de génération de code).
class AppNotification {
  final String? id; // null tant qu'elle n'est pas en base
  final String userId; // destinataire
  final String? incidentId;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const AppNotification({
    this.id,
    required this.userId,
    this.incidentId,
    required this.title,
    required this.body,
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final created = map['created_at'] as String?;
    return AppNotification(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      incidentId: map['incident_id'] as String?,
      title: map['title'] as String,
      body: map['body'] as String,
      isRead: (map['is_read'] as bool?) ?? false,
      createdAt: created == null ? null : DateTime.parse(created),
    );
  }

  // Map à insérer. id, is_read et created_at : valeurs par défaut de la base.
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'incident_id': incidentId,
      'title': title,
      'body': body,
    };
  }

  // Copie marquée comme lue (après un tap dans le centre).
  AppNotification markedRead() => AppNotification(
    id: id,
    userId: userId,
    incidentId: incidentId,
    title: title,
    body: body,
    isRead: true,
    createdAt: createdAt,
  );
}
