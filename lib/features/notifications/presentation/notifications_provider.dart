// NotificationsProvider (ChangeNotifier) : centre de notifications.
// - start : charge les notifications de l'utilisateur puis écoute en direct
//   les nouvelles (Realtime) ; chaque nouvelle est ajoutée en haut de la
//   liste ET affichée sur le téléphone (notification locale).
// - unreadCount : pastille sur la cloche.
// - markRead / markAllRead : marquer comme lu.
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/notification_repository.dart';
import '../data/notification_service.dart';
import '../domain/app_notification.dart';

typedef ShowLocal = Future<void> Function(int id, String title, String body);

class NotificationsProvider extends ChangeNotifier {
  final NotificationRepository _repository;
  final ShowLocal _showLocal;

  NotificationsProvider(this._repository, {ShowLocal? showLocal})
    : _showLocal = showLocal ?? NotificationService.instance.show;

  String? _userId;
  bool _stopped = false;
  bool loading = false;
  String? error;
  List<AppNotification> items = [];

  int get unreadCount => items.where((n) => !n.isRead).length;

  Future<void> start(String userId) async {
    _userId = userId;
    await load();
    if (_stopped) return; // déconnecté pendant le chargement
    try {
      _repository.subscribe(userId, _onNew);
    } catch (_) {
      // Pas de direct : le centre marche quand même (tirer pour actualiser).
    }
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.fetchMine(userId);
    } on SocketException {
      error = 'Pas de connexion internet.';
    } catch (_) {
      error = 'Impossible de charger les notifications. Réessayez.';
    }
    loading = false;
    notifyListeners();
  }

  // Nouvelle notification reçue en direct.
  void _onNew(AppNotification notification) {
    if (items.any((n) => n.id == notification.id)) return; // déjà là
    items = [notification, ...items];
    notifyListeners();
    // Id Android : dérivé de l'id de la notification (un entier).
    _showLocal(
      (notification.id ?? notification.body).hashCode,
      notification.title,
      notification.body,
    ).catchError((_) {}); // un échec d'affichage ne bloque rien
  }

  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead || notification.id == null) return;
    // Affichage immédiat, puis enregistrement en base.
    items = [
      for (final n in items) n.id == notification.id ? n.markedRead() : n,
    ];
    notifyListeners();
    try {
      await _repository.markRead(notification.id!);
    } catch (_) {
      // Sans réseau : restera « non lue » au prochain chargement.
    }
  }

  Future<String?> markAllRead() async {
    final userId = _userId;
    if (userId == null || unreadCount == 0) return null;
    items = [for (final n in items) n.markedRead()];
    notifyListeners();
    try {
      await _repository.markAllRead(userId);
      return null;
    } catch (_) {
      return 'Impossible d\'enregistrer. Réessayez.';
    }
  }

  void stop() {
    _stopped = true;
    try {
      _repository.unsubscribe();
    } catch (_) {}
  }
}
