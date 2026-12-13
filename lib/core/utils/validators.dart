// Validateurs des champs de formulaire (TextFormField.validator).
// Chaque fonction renvoie null si la valeur est correcte,
// sinon un message d'erreur en français.
class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Champ obligatoire';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email obligatoire';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Email invalide';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Mot de passe obligatoire';
    if (value.length < 6) return '6 caractères minimum';
    return null;
  }

  // Téléphone marocain : 06XXXXXXXX, 07XXXXXXXX, 05XXXXXXXX ou +212...
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Téléphone obligatoire';
    final digits = value.replaceAll(' ', '');
    final regex = RegExp(r'^(\+212|0)[5-7]\d{8}$');
    if (!regex.hasMatch(digits)) return 'Numéro invalide (ex : 0612345678)';
    return null;
  }
}
