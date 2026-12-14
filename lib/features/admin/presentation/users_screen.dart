// Onglet « Utilisateurs » de l'admin : tous les profils avec leur rôle.
// Changer un rôle demande une confirmation. L'admin connecté ne peut pas
// changer son propre rôle (pour ne pas perdre l'accès admin par erreur).
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/domain/profile.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/admin_repository.dart';
import 'users_provider.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UsersProvider(AdminRepository())..load(),
      child: const _UsersList(),
    );
  }
}

class _UsersList extends StatelessWidget {
  const _UsersList();

  static IconData roleIcon(String role) {
    switch (role) {
      case Profile.agent:
        return Icons.engineering;
      case Profile.admin:
        return Icons.admin_panel_settings;
      case Profile.analyste:
        return Icons.insights;
      default:
        return Icons.person;
    }
  }

  Future<void> _changeRole(
    BuildContext context,
    Profile profile,
    String role,
  ) async {
    final name = profile.fullName.isEmpty
        ? 'cet utilisateur'
        : profile.fullName;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer le rôle'),
        content: Text(
          'Donner le rôle « ${Profile.roleLabel(role)} » à $name ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await context.read<UsersProvider>().changeRole(profile, role);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Rôle mis à jour.')));
  }

  Future<void> _refresh(BuildContext context) async {
    final users = context.read<UsersProvider>();
    await users.load();
    if (users.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(users.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = context.watch<UsersProvider>();
    final myId = context.read<AuthProvider>().profile?.id;

    if (users.loading && users.profiles.isEmpty) {
      return const LoadingView(message: 'Chargement des utilisateurs…');
    }
    if (users.error != null && users.profiles.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: users.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: users.profiles.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                EmptyState(
                  icon: Icons.group_outlined,
                  message: 'Aucun utilisateur.',
                ),
              ],
            )
          : ListView.separated(
              itemCount: users.profiles.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final p = users.profiles[index];
                final isMe = p.id == myId;
                return ListTile(
                  leading: CircleAvatar(child: Icon(roleIcon(p.role))),
                  title: Text(
                    '${p.fullName.isEmpty ? 'Sans nom' : p.fullName}'
                    '${isMe ? ' (vous)' : ''}',
                  ),
                  subtitle: Text(
                    p.phone.isEmpty ? 'Pas de téléphone' : p.phone,
                  ),
                  trailing: DropdownButton<String>(
                    value: p.role,
                    underline: const SizedBox(),
                    items: [
                      for (final r in Profile.roles)
                        DropdownMenuItem(
                          value: r,
                          child: Text(Profile.roleLabel(r)),
                        ),
                    ],
                    // null = désactivé pour son propre compte.
                    onChanged: isMe
                        ? null
                        : (role) {
                            if (role != null && role != p.role) {
                              _changeRole(context, p, role);
                            }
                          },
                  ),
                );
              },
            ),
    );
  }
}
