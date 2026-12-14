// Faux NotificationRepository partagé par les tests (sans Supabase) :
// garde en mémoire les notifications insérées et simule le direct.
import 'package:citycare/features/notifications/data/notification_repository.dart';
import 'package:citycare/features/notifications/domain/app_notification.dart';

class FakeNotificationRepository extends NotificationRepository {
  final List<AppNotification> inserted = [];
  List<AppNotification> mine = [];
  final List<String> readIds = [];
  bool allRead = false;
  bool unsubscribed = false;
  bool failInsert = false;
  void Function(AppNotification)? listener;

  @override
  Future<void> insertAll(List<AppNotification> notifications) async {
    if (failInsert) throw Exception('panne');
    inserted.addAll(notifications);
  }

  @override
  Future<List<AppNotification>> fetchMine(String userId) async => mine;

  @override
  Future<void> markRead(String id) async => readIds.add(id);

  @override
  Future<void> markAllRead(String userId) async => allRead = true;

  @override
  void subscribe(String userId, void Function(AppNotification) onInsert) {
    listener = onInsert;
  }

  @override
  void unsubscribe() => unsubscribed = true;
}
