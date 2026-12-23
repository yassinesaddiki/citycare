// NotificationRepository : accès Supabase à la table "notifications".
// - insertAll : appelé par l'admin et l'agent à chaque changement de statut
// - fetchMine, markRead, markAllRead : centre de notifications
// - subscribe : écoute en direct (Realtime) les nouvelles notifications
// Droits vérifiés côté serveur par la RLS (supabase/notifications.sql).
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_notification.dart';

class NotificationRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  RealtimeChannel? _channel;

  Future<void> insertAll(List<AppNotification> notifications) async {
    if (notifications.isEmpty) return;
    await _client.from('notifications').insert([
      for (final n in notifications) n.toMap(),
    ]);
  }

  // Les 50 dernières notifications de l'utilisateur, les plus récentes d'abord.
  Future<List<AppNotification>> fetchMine(String userId) async {
    final rows = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return [for (final row in rows) AppNotification.fromMap(row)];
  }

  Future<void> markRead(String id) async {
    await _client.from('notifications').update({'is_read': true}).eq('id', id);
  }

  Future<void> markAllRead(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  // S'abonne aux INSERT de notifications où user_id = [userId].
  void subscribe(String userId, void Function(AppNotification) onInsert) {
    unsubscribe();
    _channel = _client
        .channel('notifications-$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) =>
              onInsert(AppNotification.fromMap(payload.newRecord)),
        )
        .subscribe();
  }

  void unsubscribe() {
    final channel = _channel;
    if (channel != null) _client.removeChannel(channel);
    _channel = null;
  }
}
