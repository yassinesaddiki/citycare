// AuthProvider (ChangeNotifier) : garde l'état de connexion de l'app.
// - initializing : true pendant la vérification de la session au démarrage
// - profile : le profil connecté (null = personne n'est connecté)
// Les méthodes renvoient null si tout va bien, sinon un message d'erreur
// en français que l'écran affiche dans une SnackBar.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';
import '../domain/auth_errors.dart';
import '../domain/profile.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  bool initializing = true;
  bool loading = false;
  Profile? profile;

  bool get isLoggedIn => profile != null;

  // Appelé au démarrage : si une session existe, on charge le profil.
  Future<void> init() async {
    final user = _repository.currentUser;
    if (user != null) {
      try {
        await _loadProfile(user);
      } catch (_) {
        // Pas de réseau ou profil illisible : retour à l'écran de connexion.
        profile = null;
      }
    }
    initializing = false;
    notifyListeners();
  }

  Future<String?> signIn(String email, String password) {
    return _run(() async {
      await _repository.signIn(email.trim(), password);
      await _loadProfile(_repository.currentUser!);
    });
  }

  Future<String?> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) {
    return _run(() async {
      await _repository.signUp(
        fullName: fullName.trim(),
        phone: phone.replaceAll(' ', ''),
        email: email.trim(),
        password: password,
      );
      await _loadProfile(_repository.currentUser!);
    });
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } catch (_) {
      // Même sans réseau, on déconnecte localement.
    }
    profile = null;
    notifyListeners();
  }

  // Lit le profil. S'il manque (insertion ratée lors de l'inscription),
  // on le recrée avec le rôle citoyen et les infos saisies à l'inscription.
  Future<void> _loadProfile(User user) async {
    var loaded = await _repository.fetchProfile(user.id);
    if (loaded == null) {
      final data = user.userMetadata ?? {};
      loaded = Profile(
        id: user.id,
        fullName: (data['full_name'] as String?) ?? '',
        phone: (data['phone'] as String?) ?? '',
        role: Profile.citoyen,
      );
      await _repository.insertProfile(loaded);
    }
    profile = loaded;
  }

  // Exécute une action avec loading = true et transforme les erreurs
  // en message français.
  Future<String?> _run(Future<void> Function() action) async {
    loading = true;
    notifyListeners();
    String? error;
    try {
      await action();
    } on AuthRetryableFetchException {
      // Erreur réseau côté Supabase Auth.
      error = 'Pas de connexion internet.';
    } on AuthException catch (e) {
      error = authErrorMessage(e.code, e.message);
    } on SocketException {
      error = 'Pas de connexion internet.';
    } on PostgrestException {
      error = 'Impossible de charger votre profil. Réessayez.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    loading = false;
    notifyListeners();
    return error;
  }
}
