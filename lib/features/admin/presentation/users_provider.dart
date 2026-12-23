// UsersProvider (ChangeNotifier) : liste des utilisateurs et changement
// de rôle par l'admin. changeRole renvoie null si tout va bien,
// sinon un message français.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../data/admin_repository.dart';

class UsersProvider extends ChangeNotifier {
  final AdminRepository _repository;

  UsersProvider(this._repository);

  List<Profile> profiles = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profiles = await _repository.fetchProfiles();
    } catch (e) {
      error = _message(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<String?> changeRole(Profile profile, String role) async {
    if (!Profile.roles.contains(role)) return 'Rôle inconnu.';
    if (profile.role == role) return null;
    try {
      await _repository.updateRole(profile.id, role);
    } catch (e) {
      return _message(e);
    }
    // Remplace le profil dans la liste (Profile est immuable).
    final index = profiles.indexWhere((p) => p.id == profile.id);
    if (index != -1) {
      profiles[index] = Profile(
        id: profile.id,
        fullName: profile.fullName,
        phone: profile.phone,
        role: role,
      );
    }
    notifyListeners();
    return null;
  }

  static String _message(Object e) {
    if (e is SocketException) return 'Pas de connexion internet.';
    if (e is PostgrestException) {
      return 'Action refusée par le serveur. Réessayez.';
    }
    return 'Une erreur est survenue. Réessayez.';
  }
}
