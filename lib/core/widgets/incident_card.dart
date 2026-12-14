// IncidentCard : carte affichée dans les listes de signalements.
// Montre l'icône de catégorie, le code, l'adresse, la date et le statut,
// et un badge rouge « En retard » si [isLate] est vrai (calculé par
// l'écran avec DeadlineRules : le widget ne contient pas de règle métier).
// Pour l'instant elle reçoit des champs simples ; quand le modèle Incident
// existera, on pourra passer ses champs directement.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'category_icon.dart';
import 'status_chip.dart';

class IncidentCard extends StatelessWidget {
  final String code; // ex : CC-20261213-4821
  final String category;
  final String status;
  final String? address;
  final DateTime? createdAt;
  final bool isLate;
  final VoidCallback? onTap;

  const IncidentCard({
    super.key,
    required this.code,
    required this.category,
    required this.status,
    this.address,
    this.createdAt,
    this.isLate = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final date = createdAt == null
        ? ''
        : DateFormat('dd/MM/yyyy HH:mm').format(createdAt!);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CategoryIcon(category: category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CategoryIcon.label(category),
                      style: textTheme.titleMedium,
                    ),
                    Text(code, style: textTheme.bodySmall),
                    if (address != null && address!.isNotEmpty)
                      Text(
                        address!,
                        style: textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (date.isNotEmpty) Text(date, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusChip(status: status),
                  if (isLate) ...[const SizedBox(height: 6), const LateBadge()],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Badge rouge « En retard » (ticket ouvert après son échéance).
// Réutilisé dans le détail du ticket.
class LateBadge extends StatelessWidget {
  const LateBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 14, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'En retard',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
