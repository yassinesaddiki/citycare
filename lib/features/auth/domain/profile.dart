// Modèle Profile : une ligne de la table "profiles" (un profil par utilisateur).
// Le rôle décide de l'écran d'accueil : citoyen, agent, admin ou analyste.
class Profile {
  // Les 4 rôles possibles (identiques à la contrainte check en SQL).
  static const String citoyen = 'citoyen';
  static const String agent = 'agent';
  static const String admin = 'admin';
  static const String analyste = 'analyste';

  static const List<String> roles = [citoyen, agent, admin, analyste];

  // Libellé français d'un rôle.
  static String roleLabel(String role) {
    switch (role) {
      case agent:
        return 'Agent';
      case admin:
        return 'Administrateur';
      case analyste:
        return 'Analyste';
      default:
        return 'Citoyen';
    }
  }

  final String id;
  final String fullName;
  final String phone;
  final String role;

  const Profile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
  });

  // Construit un Profile à partir d'une ligne renvoyée par Supabase.
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: (map['full_name'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      role: (map['role'] as String?) ?? citoyen,
    );
  }

  // Transforme le Profile en Map pour l'insérer dans Supabase.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'role': role,
    };
  }
}
