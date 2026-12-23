// Traduit les erreurs de Supabase Auth en messages français
// compréhensibles par l'utilisateur. Fonction pure (facile à tester).
String authErrorMessage(String? code, String message) {
  switch (code) {
    case 'invalid_credentials':
      return 'Email ou mot de passe incorrect.';
    case 'user_already_exists':
    case 'email_exists':
      return 'Un compte existe déjà avec cet email.';
    case 'weak_password':
      return 'Mot de passe trop faible (6 caractères minimum).';
    case 'email_address_invalid':
      return 'Adresse email invalide.';
    case 'email_not_confirmed':
      return 'Email non confirmé. Vérifiez votre boîte mail.';
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
  }
  // Anciennes versions de Supabase : pas de code, seulement le message.
  if (message.contains('Invalid login credentials')) {
    return 'Email ou mot de passe incorrect.';
  }
  if (message.contains('already registered')) {
    return 'Un compte existe déjà avec cet email.';
  }
  return 'Erreur d\'authentification. Réessayez.';
}
