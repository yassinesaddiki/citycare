// IncidentRepository : seul endroit qui parle à Supabase pour les incidents
// (table "incidents" et bucket de photos "incident-photos").
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/duplicate_rules.dart';
import '../domain/incident.dart';
import '../domain/status_rules.dart';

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

  // Tickets ouverts de la catégorie [category] autour de la position
  // (carré d'environ 110 m de côté). La vraie distance (50 m) est
  // calculée ensuite par DuplicateRules.
  Future<List<Incident>> fetchOpenNearby(
    String category,
    double latitude,
    double longitude,
  ) async {
    const margin = DuplicateRules.searchMarginDegrees;
    final rows = await _client
        .from('incidents')
        .select()
        .eq('category', category)
        .inFilter('status', StatusRules.openStatuses)
        .gte('latitude', latitude - margin)
        .lte('latitude', latitude + margin)
        .gte('longitude', longitude - margin)
        .lte('longitude', longitude + margin);
    return [for (final row in rows) Incident.fromMap(row)];
  }

  // « Moi aussi » : +1 sur le compteur du ticket. La mise à jour ne passe
  // que si le compteur n'a pas bougé entre-temps et que le ticket est
  // toujours ouvert ; sinon on lève IncidentAlreadyChangedException.
  Future<void> addMeToo(Incident incident) async {
    final rows = await _client
        .from('incidents')
        .update({'me_too_count': incident.meTooCount + 1})
        .eq('id', incident.id!)
        .eq('me_too_count', incident.meTooCount)
        .inFilter('status', StatusRules.openStatuses)
        .select();
    if (rows.isEmpty) throw IncidentAlreadyChangedException();
  }

  // Le citoyen modifie SON ticket (champs autorisés ou clôture).
  // La mise à jour ne passe que si le ticket a encore le statut [fromStatus] ;
  // sinon il a changé entre-temps → IncidentAlreadyChangedException.
  Future<void> updateMyIncident(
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

  // Le citoyen supprime SON ticket (seulement à soumis ou valide).
  Future<void> deleteMyIncident(String id) async {
    final rows = await _client
        .from('incidents')
        .delete()
        .eq('id', id)
        .inFilter('status', [StatusRules.soumis, StatusRules.valide])
        .select();
    if (rows.isEmpty) throw IncidentAlreadyChangedException();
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
