// IncidentCard : carte affichée dans les listes de signalements.
// Montre l'icône de catégorie, le code, l'adresse, la date et le statut.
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
  final VoidCallback? onTap;

  const IncidentCard({
    super.key,
    required this.code,
    required this.category,
    required this.status,
    this.address,
    this.createdAt,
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
                    Text(CategoryIcon.label(category),
                        style: textTheme.titleMedium),
                    Text(code, style: textTheme.bodySmall),
                    if (address != null && address!.isNotEmpty)
                      Text(
                        address!,
                        style: textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (date.isNotEmpty)
                      Text(date, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: status),
            ],
          ),
        ),
      ),
    );
  }
}
