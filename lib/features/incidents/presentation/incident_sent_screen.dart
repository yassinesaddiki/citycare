// Écran de confirmation affiché après l'envoi d'un signalement :
// montre le code du ticket et son statut « Soumis ».
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';

class IncidentSentScreen extends StatelessWidget {
  final String code;

  const IncidentSentScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Signalement envoyé')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 80, color: colors.primary),
              const SizedBox(height: 16),
              Text('Merci pour votre signalement !',
                  style: textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              const Text('Code de votre ticket'),
              const SizedBox(height: 4),
              SelectableText(
                code,
                style: textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const StatusChip(status: 'soumis'),
              const SizedBox(height: 12),
              Text(
                'Conservez ce code pour suivre votre signalement.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Retour à l\'accueil',
                icon: Icons.home,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
