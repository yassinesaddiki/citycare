// NotificationScope : enveloppe l'écran d'accueil de l'utilisateur connecté.
// À l'ouverture : demande la permission (Android 13+), crée le
// NotificationsProvider et démarre l'écoute. À la déconnexion (l'accueil
// disparaît) : arrête l'écoute. La cloche et le centre lisent ce provider.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/notification_repository.dart';
import '../data/notification_service.dart';
import 'notifications_provider.dart';

class NotificationScope extends StatefulWidget {
  final String userId;
  final Widget child;

  const NotificationScope({
    super.key,
    required this.userId,
    required this.child,
  });

  @override
  State<NotificationScope> createState() => _NotificationScopeState();
}

class _NotificationScopeState extends State<NotificationScope> {
  final NotificationsProvider _provider = NotificationsProvider(
    NotificationRepository(),
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await NotificationService.instance.requestPermission();
    } catch (_) {
      // Refus ou erreur : l'app fonctionne sans notifications système.
    }
    if (mounted) await _provider.start(widget.userId);
  }

  @override
  void dispose() {
    _provider.stop();
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(value: _provider, child: widget.child);
  }
}
