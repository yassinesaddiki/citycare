// Modèle Incident : une ligne de la table "incidents" (un signalement).
// fromMap / toMap sont écrits à la main (pas de génération de code).
class Incident {
  // Niveaux d'urgence ressentie (valeurs stockées en base).
  static const String faible = 'faible';
  static const String normale = 'normale';
  static const String haute = 'haute';
  static const List<String> urgencies = [faible, normale, haute];

  // Libellé français d'une urgence (« haute » s'affiche « Urgente »).
  static String urgencyLabel(String urgency) {
    switch (urgency) {
      case faible:
        return 'Faible';
      case haute:
        return 'Urgente';
      default:
        return 'Normale';
    }
  }

  final String? id; // null tant que le ticket n'est pas en base
  final String code; // ex : CC-20261213-4821
  final String category;
  final String? description;
  final String urgency;
  final String status;
  final String? rejectReason;
  final String? priority; // basse, moyenne, haute, critique (fixée par l'admin)
  final String? subcategory; // fixée par l'admin à la validation
  final double? latitude;
  final double? longitude;
  final String? address;
  final List<String> photoUrls;
  final String? afterPhotoUrl;
  final bool isAnonymous;
  final String? reporterId;
  final String? agentId;
  final int meTooCount;
  final DateTime? createdAt;

  const Incident({
    this.id,
    required this.code,
    required this.category,
    this.description,
    this.urgency = normale,
    this.status = 'soumis',
    this.rejectReason,
    this.priority,
    this.subcategory,
    this.latitude,
    this.longitude,
    this.address,
    this.photoUrls = const [],
    this.afterPhotoUrl,
    this.isAnonymous = false,
    this.reporterId,
    this.agentId,
    this.meTooCount = 0,
    this.createdAt,
  });

  // Construit un Incident à partir d'une ligne renvoyée par Supabase.
  factory Incident.fromMap(Map<String, dynamic> map) {
    final created = map['created_at'] as String?;
    return Incident(
      id: map['id'] as String?,
      code: map['code'] as String,
      category: map['category'] as String,
      description: map['description'] as String?,
      urgency: (map['urgency'] as String?) ?? normale,
      status: (map['status'] as String?) ?? 'soumis',
      rejectReason: map['reject_reason'] as String?,
      priority: map['priority'] as String?,
      subcategory: map['subcategory'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      address: map['address'] as String?,
      photoUrls: List<String>.from((map['photo_urls'] as List?) ?? []),
      afterPhotoUrl: map['after_photo_url'] as String?,
      isAnonymous: (map['is_anonymous'] as bool?) ?? false,
      reporterId: map['reporter_id'] as String?,
      agentId: map['agent_id'] as String?,
      meTooCount: (map['me_too_count'] as int?) ?? 0,
      createdAt: created == null ? null : DateTime.parse(created),
    );
  }

  // Map à insérer dans Supabase. id, created_at, updated_at, agent_id,
  // me_too_count, priority et subcategory ne sont pas envoyés : la base met
  // ses valeurs par défaut (l'admin fixe priorité et sous-catégorie).
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'category': category,
      'description': description,
      'urgency': urgency,
      'status': status,
      'reject_reason': rejectReason,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'photo_urls': photoUrls,
      'after_photo_url': afterPhotoUrl,
      'is_anonymous': isAnonymous,
      'reporter_id': reporterId,
    };
  }
}
