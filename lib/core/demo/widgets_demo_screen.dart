// ÉCRAN DE DÉMO TEMPORAIRE : montre le thème et tous les widgets partagés.
// À supprimer quand les vrais écrans (auth, incidents...) seront prêts.
import 'package:material_ui/material_ui.dart';

import '../widgets/category_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/incident_card.dart';
import '../widgets/loading_view.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';

class WidgetsDemoScreen extends StatefulWidget {
  const WidgetsDemoScreen({super.key});

  @override
  State<WidgetsDemoScreen> createState() => _WidgetsDemoScreenState();
}

class _WidgetsDemoScreenState extends State<WidgetsDemoScreen> {
  bool _loading = false;

  static const _statuses = [
    'soumis', 'valide', 'assigne', 'en_cours', 'resolu', 'cloture', 'rejete',
  ];

  // Simule un envoi de 2 secondes pour montrer l'état "chargement" du bouton.
  Future<void> _simulateSend() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signalement envoyé (démo)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Démo des widgets')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _title('StatusChip'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in _statuses) StatusChip(status: s)],
          ),
          _title('CategoryIcon'),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              for (final c in CategoryIcon.all)
                Column(
                  children: [
                    CategoryIcon(category: c),
                    const SizedBox(height: 4),
                    Text(CategoryIcon.label(c),
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
            ],
          ),
          _title('IncidentCard'),
          IncidentCard(
            code: 'CC-20261213-4821',
            category: 'eclairage',
            status: 'soumis',
            address: 'Boulevard Mohammed VI, Oujda',
            createdAt: DateTime(2026, 12, 13, 9, 30),
            onTap: () {},
          ),
          IncidentCard(
            code: 'CC-20261212-1177',
            category: 'dechets',
            status: 'en_cours',
            address: 'Quartier Al Qods, Oujda',
            createdAt: DateTime(2026, 12, 12, 17, 5),
          ),
          IncidentCard(
            code: 'CC-20261210-0042',
            category: 'voirie',
            status: 'rejete',
            address: 'Route de Taza, Oujda',
            createdAt: DateTime(2026, 12, 10, 11, 0),
          ),
          _title('PrimaryButton'),
          PrimaryButton(
            label: 'Envoyer le signalement',
            icon: Icons.send,
            loading: _loading,
            onPressed: _simulateSend,
          ),
          const SizedBox(height: 12),
          const PrimaryButton(label: 'Bouton désactivé', onPressed: null),
          _title('EmptyState'),
          const SizedBox(
            height: 180,
            child: EmptyState(
              icon: Icons.inbox,
              message: 'Aucun signalement pour le moment',
            ),
          ),
          _title('LoadingView'),
          const SizedBox(
            height: 120,
            child: LoadingView(message: 'Chargement...'),
          ),
        ],
      ),
    );
  }

  // Petit titre de section.
  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
