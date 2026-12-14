// AdminRepository : accès Supabase pour l'administrateur
// (tickets à traiter, liste des agents, profils et rôles).
// Les droits sont vérifiés côté serveur par la RLS (supabase/policies_admin.sql).
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../../incidents/domain/incident.dart';

// Levée quand le ticket a changé entre-temps (ex : un autre admin l'a traité).
class IncidentAlreadyChangedException implements Exception {}

class AdminRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  // Tickets d'un statut, du plus ancien au plus récent (premier arrivé,
  // premier traité).
  Future<List<Incident>> fetchIncidentsByStatus(String status) async {
    final rows = await _client
        .from('incidents')
        .select()
        .eq('status', status)
        .order('created_at', ascending: true);
    return [for (final row in rows) Incident.fromMap(row)];
  }

  Future<List<Profile>> fetchAgents() async {
    final rows = await _client
        .from('profiles')
        .select()
        .eq('role', Profile.agent)
        .order('full_name');
    return [for (final row in rows) Profile.fromMap(row)];
  }

  Future<List<Profile>> fetchProfiles() async {
    final rows = await _client.from('profiles').select().order('full_name');
    return [for (final row in rows) Profile.fromMap(row)];
  }

  // Met à jour un ticket SEULEMENT s'il a encore le statut [fromStatus].
  // Si aucune ligne n'est modifiée, le ticket a déjà changé.
  Future<void> updateIncident(
    String id,
    String fromStatus,
    Map<String, dynamic> values,
  ) async {
    final rows = await _client
        .from('incidents')
        .update({
          ...values,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .eq('status', fromStatus)
        .select();
    if (rows.isEmpty) throw IncidentAlreadyChangedException();
  }

  Future<void> updateRole(String userId, String role) async {
    await _client.from('profiles').update({'role': role}).eq('id', userId);
  }
}
