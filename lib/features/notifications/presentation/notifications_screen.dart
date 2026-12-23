// Centre de notifications : liste des notifications de l'utilisateur,
// les plus récentes en haut. Non lue = pastille et texte en gras.
// Toucher une notification la marque comme lue ; « Tout marquer comme lu ».
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_view.dart';
import 'notifications_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final provider = context.read<NotificationsProvider>();
    await provider.load();
    if (provider.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  Future<void> _markAll(BuildContext context) async {
    final error = await context.read<NotificationsProvider>().markAllRead();
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (provider.unreadCount > 0)
            IconButton(
              tooltip: 'Tout marquer comme lu',
              icon: const Icon(Icons.done_all),
              onPressed: () => _markAll(context),
            ),
        ],
      ),
      body: _body(context, provider),
    );
  }

  Widget _body(BuildContext context, NotificationsProvider provider) {
    // Premier chargement.
    if (provider.loading && provider.items.isEmpty) {
      return const LoadingView(message: 'Chargement des notifications…');
    }

    // Erreur sans données : message + bouton Réessayer.
    if (provider.error != null && provider.items.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: provider.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: provider.items.isEmpty
          // ListView pour que le geste « tirer pour actualiser » marche.
          ? ListView(
              children: const [
                SizedBox(height: 120),
                EmptyState(
                  icon: Icons.notifications_none,
                  message: 'Aucune notification pour le moment.',
                ),
              ],
            )
          : ListView.separated(
              itemCount: provider.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = provider.items[index];
                final date = n.createdAt == null
                    ? ''
                    : DateFormat('dd/MM/yyyy HH:mm')
                          .format(n.createdAt!.toLocal());
                return ListTile(
                  leading: Icon(
                    n.isRead ? Icons.notifications_none : Icons.notifications,
                    color: n.isRead
                        ? null
                        : Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(date.isEmpty ? n.body : '${n.body}\n$date'),
                  isThreeLine: date.isNotEmpty,
                  onTap: () => provider.markRead(n),
                );
              },
            ),
    );
  }
}
