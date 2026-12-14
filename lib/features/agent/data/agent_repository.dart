// AgentRepository : accès Supabase pour l'agent municipal
// (ses tickets assignés, l'auteur d'un ticket, la photo « après »).
// Les droits sont vérifiés côté serveur par la RLS (supabase/policies_agent.sql).
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/profile.dart';
import '../../incidents/data/incident_repository.dart';
import '../../incidents/domain/incident.dart';

class AgentRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  // Tickets de l'agent connecté pour un statut, du plus ancien au plus récent.
  Future<List<Incident>> fetchMyTasks(String status) async {
    final rows = await _client
        .from('incidents')
        .select()
        .eq('agent_id', _client.auth.currentUser!.id)
        .eq('status', status)
        .order('created_at', ascending: true);
    return [for (final row in rows) Incident.fromMap(row)];
  }

  // Profil de l'auteur d'un ticket. null si la RLS le cache
  // (ticket anonyme) ou si le profil n'existe pas.
  Future<Profile?> fetchReporter(String reporterId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', reporterId)
        .maybeSingle();
    return row == null ? null : Profile.fromMap(row);
  }

  // Envoie la photo « après » et renvoie son URL publique.
  // Nom unique (heure en millisecondes) : un nouvel essai ne bute pas
  // sur un fichier qui existe déjà.
  Future<String> uploadAfterPhoto(String code, XFile file) async {
    final bytes = await file.readAsBytes();
    final millis = DateTime.now().millisecondsSinceEpoch;
    final path = '$code/apres_$millis.jpg';
    final storage = _client.storage.from(IncidentRepository.bucket);
    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    return storage.getPublicUrl(path);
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
}
