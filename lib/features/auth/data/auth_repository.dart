// AuthRepository : seul endroit qui parle à Supabase pour l'authentification
// et la table "profiles". Les écrans ne l'utilisent jamais directement :
// ils passent par AuthProvider.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/profile.dart';

class AuthRepository {
  // Getter (et non variable) : le client n'est lu qu'au moment de l'appel.
  // Cela permet de créer un faux repository dans les tests sans Supabase.
  SupabaseClient get _client => Supabase.instance.client;

  // Utilisateur connecté (null si personne). La session est gardée
  // automatiquement par supabase_flutter entre deux lancements.
  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  // Crée le compte puis insère la ligne "profiles" avec le rôle citoyen.
  Future<void> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
    final user = response.user;
    // Sans session, "Confirm email" est activé dans Supabase :
    // on ne peut pas insérer le profil tout de suite.
    if (user == null || response.session == null) {
      throw const AuthException(
        'Confirmez votre email',
        code: 'email_not_confirmed',
      );
    }
    await insertProfile(Profile(
      id: user.id,
      fullName: fullName,
      phone: phone,
      role: Profile.citoyen,
    ));
  }

  Future<void> insertProfile(Profile profile) async {
    await _client.from('profiles').insert(profile.toMap());
  }

  // Lit le profil de l'utilisateur. Renvoie null si la ligne n'existe pas.
  Future<Profile?> fetchProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return Profile.fromMap(row);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
