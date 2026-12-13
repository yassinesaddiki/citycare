// RoleHomeScaffold : squelette commun aux 4 écrans d'accueil.
// AppBar (titre + actions) en haut, NavigationBar en bas, et la page
// de l'onglet sélectionné au milieu.
import 'package:material_ui/material_ui.dart';

// Un onglet de la NavigationBar : libellé, icône et page affichée.
class RoleTab {
  final String label;
  final IconData icon;
  final Widget page;

  const RoleTab({required this.label, required this.icon, required this.page});
}

class RoleHomeScaffold extends StatefulWidget {
  final String title;
  final List<RoleTab> tabs;
  final List<Widget> actions;

  const RoleHomeScaffold({
    super.key,
    required this.title,
    required this.tabs,
    this.actions = const [],
  });

  @override
  State<RoleHomeScaffold> createState() => _RoleHomeScaffoldState();
}

class _RoleHomeScaffoldState extends State<RoleHomeScaffold> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final tab = widget.tabs[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} · ${tab.label}'),
        actions: widget.actions,
      ),
      body: tab.page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in widget.tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}
