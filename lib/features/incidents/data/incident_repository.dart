// IncidentRepository : seul endroit qui parle à Supabase pour les incidents
// (table "incidents" et bucket de photos "incident-photos").
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/incident.dart';

// Levée quand le ticket a changé entre-temps (ex : un autre admin l'a traité).
// Partagée par les repositories admin et agent.
class IncidentAlreadyChangedException implements Exception {}

class IncidentRepository {
  static const String bucket = 'incident-photos';

  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  String? get currentUserId => _client.auth.currentUser?.id;

  // Envoie une photo dans le bucket public et renvoie son URL publique.
  // Chemin : <code du ticket>/photo_<numéro>.jpg
  Future<String> uploadPhoto(String code, int index, XFile file) async {
    final bytes = await file.readAsBytes();
    final path = '$code/photo_$index.jpg';
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  Future<void> insertIncident(Incident incident) async {
    await _client.from('incidents').insert(incident.toMap());
  }

  // Tickets du citoyen connecté, du plus récent au plus ancien.
  Future<List<Incident>> fetchMyIncidents() async {
    final rows = await _client
        .from('incidents')
        .select()
        .eq('reporter_id', currentUserId!)
        .order('created_at', ascending: false);
    return [for (final row in rows) Incident.fromMap(row)];
  }
}
