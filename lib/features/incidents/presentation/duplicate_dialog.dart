// Dialogue « Déjà signalé ? » : affiché avant l'envoi quand un ticket ouvert
// de même catégorie existe à 50 m ou moins. Le citoyen choisit :
//  - « Moi aussi » : on ajoute son soutien au ticket existant (pas de doublon)
//  - « C'est un autre problème » : on crée quand même son ticket
//  - Annuler (ou toucher à côté) : on revient au formulaire.
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/duplicate_rules.dart';

enum DuplicateChoice { meToo, createAnyway }

// Ouvre le dialogue et renvoie le choix (null = annulé).
Future<DuplicateChoice?> showDuplicateDialog(
  BuildContext context,
  DuplicateMatch match,
) {
  return showDialog<DuplicateChoice>(
    context: context,
    builder: (_) => _DuplicateDialog(match: match),
  );
}

class _DuplicateDialog extends StatelessWidget {
  final DuplicateMatch match;

  const _DuplicateDialog({required this.match});

  @override
  Widget build(BuildContext context) {
    final incident = match.incident;
    final textTheme = Theme.of(context).textTheme;
    final people = incident.meTooCount + 1; // l'auteur + les soutiens

    return AlertDialog(
      title: const Text('Déjà signalé ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Un problème de la même catégorie a déjà été signalé à '
            '${match.distance.round()} m de vous.',
          ),
          const SizedBox(height: 16),
          if (incident.photoUrls.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                incident.photoUrls.first,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 140,
                  child: Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                CategoryIcon.icon(incident.category),
                color: CategoryIcon.color(incident.category),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  CategoryIcon.label(incident.category),
                  style: textTheme.titleSmall,
                ),
              ),
              StatusChip(status: incident.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(incident.code, style: textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(
            people == 1
                ? 'Signalé par 1 personne.'
                : 'Signalé par $people personnes.',
          ),
          const SizedBox(height: 8),
          const Text('Est-ce le même problème ?'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, DuplicateChoice.createAnyway),
          child: const Text('C\'est un autre problème'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, DuplicateChoice.meToo),
          icon: const Icon(Icons.thumb_up_alt_outlined),
          label: const Text('Moi aussi'),
        ),
      ],
    );
  }
}
