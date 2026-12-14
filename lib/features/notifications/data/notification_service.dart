// NotificationService : affiche des notifications locales sur le téléphone
// (flutter_local_notifications). Pas de push FCM : les notifications
// n'arrivent que lorsque l'application est ouverte.
// Une seule instance pour toute l'app : NotificationService.instance.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/status_tracker.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  // Canal Android (visible dans les réglages de notifications du téléphone).
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'statut_tickets',
        'Statut de mes signalements',
        channelDescription:
            'Prévient quand le statut d\'un de vos signalements change.',
        importance: Importance.high,
        priority: Priority.high,
      );

  // À appeler une fois au démarrage (main.dart).
  Future<void> init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  // Android 13+ : demande l'autorisation d'afficher des notifications.
  // Sur les versions plus anciennes, l'autorisation est déjà accordée.
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // Affiche une notification. [id] identique = remplace la précédente
  // (une seule notification par ticket dans la barre).
  Future<void> show(int id, StatusNotification notification) async {
    if (!_ready) return;
    await _plugin.show(
      id: id,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(android: _androidDetails),
    );
  }
}
