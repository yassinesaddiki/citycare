// IncidentUpdatesRepository : écoute en direct (Supabase Realtime) les
// modifications des tickets du citoyen connecté.
// Prérequis : table incidents ajoutée à la publication Realtime
// (supabase/realtime_incidents.sql). La RLS s'applique aussi au direct :
// le citoyen ne reçoit que les lignes qu'il a le droit de lire.
import 'package:supabase_flutter/supabase_flutter.dart';

class IncidentUpdatesRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  RealtimeChannel? _channel;

  String? get currentUserId => _client.auth.currentUser?.id;

  // Statut actuel de chaque ticket du citoyen : {id du ticket: statut}.
  Future<Map<String, String>> fetchMyStatuses(String userId) async {
    final rows = await _client
        .from('incidents')
        .select('id, status')
        .eq('reporter_id', userId);
    return {
      for (final row in rows) row['id'] as String: row['status'] as String,
    };
  }

  // S'abonne aux UPDATE de la table incidents où reporter_id = [userId]
  // (filtre côté serveur). [onUpdate] reçoit la nouvelle ligne.
  void subscribe(
    String userId,
    void Function(Map<String, dynamic> record) onUpdate,
  ) {
    unsubscribe();
    _channel = _client
        .channel('incidents-$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'incidents',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'reporter_id',
            value: userId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  // Arrête l'écoute (déconnexion).
  void unsubscribe() {
    final channel = _channel;
    if (channel != null) _client.removeChannel(channel);
    _channel = null;
  }
}
