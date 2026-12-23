// NotificationBell : icône cloche dans la barre du haut, avec une pastille
// indiquant le nombre de notifications non lues. Ouvre le centre.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'notifications_provider.dart';
import 'notifications_screen.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();
    final unread = provider.unreadCount;

    return IconButton(
      tooltip: 'Notifications',
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? '9+' : '$unread'),
        child: Icon(
          unread > 0 ? Icons.notifications : Icons.notifications_none,
        ),
      ),
      onPressed: () => Navigator.push(
        context,
        // Même provider pour le centre (la liste reste à jour en direct).
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: const NotificationsScreen(),
          ),
        ),
      ),
    );
  }
}
