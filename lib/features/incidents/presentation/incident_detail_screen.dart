// Détail d'un ticket : photos, catégorie, statut, lieu, description
// échéance (badge « En retard » si dépassée) et frise des statuts.
// Il reçoit l'Incident déjà chargé : aucun appel réseau ici.
// [actions] (facultatif) : boutons affichés en bas, ex : ceux de l'admin.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/incident_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/deadline_rules.dart';
import '../domain/incident.dart';
import '../domain/priority_rules.dart';
import '../domain/status_rules.dart';

class IncidentDetailScreen extends StatelessWidget {
  final Incident incident;
  final Widget? actions; // boutons en bas (ex : ceux de l'admin)

  const IncidentDetailScreen({super.key, required this.incident, this.actions});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final i = incident;
    final date = i.createdAt == null
        ? null
        : DateFormat('dd/MM/yyyy HH:mm').format(i.createdAt!.toLocal());
    final place = (i.address != null && i.address!.isNotEmpty)
        ? i.address!
        : (i.latitude != null && i.longitude != null)
        ? '${i.latitude!.toStringAsFixed(5)}, '
              '${i.longitude!.toStringAsFixed(5)}'
        : 'Non renseigné';
    final due = DeadlineRules.deadline(i);

    return Scaffold(
      appBar: AppBar(title: Text(i.code)),
      bottomNavigationBar: actions == null
          ? null
          : SafeArea(
              child: Padding(padding: const EdgeInsets.all(12), child: actions),
            ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (i.photoUrls.isNotEmpty) _PhotoCarousel(urls: i.photoUrls),
          const SizedBox(height: 16),

          // En-tête : catégorie + statut
          Row(
            children: [
              CategoryIcon(category: i.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CategoryIcon.label(i.category),
                      style: textTheme.titleLarge,
                    ),
                    SelectableText(i.code, style: textTheme.bodySmall),
                  ],
                ),
              ),
              StatusChip(status: i.status),
            ],
          ),
          const Divider(height: 32),

          // Informations
          _InfoRow(icon: Icons.place_outlined, label: 'Lieu', value: place),
          if (date != null)
            _InfoRow(icon: Icons.event, label: 'Signalé le', value: date),
          // Échéance (création + délai cible) tant que le ticket est ouvert.
          if (due != null && StatusRules.isOpen(i.status))
            _InfoRow(
              icon: Icons.timer_outlined,
              label: 'Échéance',
              value: DateFormat('dd/MM/yyyy HH:mm').format(due.toLocal()),
              trailing: DeadlineRules.isLate(i, DateTime.now())
                  ? const LateBadge()
                  : null,
            ),
          if (i.subcategory != null)
            _InfoRow(
              icon: Icons.label_outline,
              label: 'Sous-catégorie',
              value: i.subcategory!,
            ),
          _InfoRow(
            icon: Icons.priority_high,
            label: 'Urgence ressentie',
            value: Incident.urgencyLabel(i.urgency),
          ),
          // Priorité fixée par l'admin à la validation.
          if (i.priority != null)
            _InfoRow(
              icon: Icons.flag_outlined,
              label: 'Priorité',
              value: PriorityRules.label(i.priority!),
            ),
          if (i.isAnonymous)
            const _InfoRow(
              icon: Icons.visibility_off_outlined,
              label: 'Anonymat',
              value: 'Signalement anonyme',
            ),
          if (i.description != null && i.description!.isNotEmpty)
            _InfoRow(
              icon: Icons.notes,
              label: 'Description',
              value: i.description!,
            ),
          if (i.status == StatusRules.rejete)
            _InfoRow(
              icon: Icons.block,
              label: 'Motif du rejet',
              value: i.rejectReason == null
                  ? 'Non précisé'
                  : StatusRules.rejectReasonLabel(i.rejectReason!),
            ),
          const Divider(height: 32),

          // Frise des statuts
          Text('Suivi', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          _StatusTimeline(status: i.status),

          // Photo « après » (preuve de résolution par l'agent)
          if (i.afterPhotoUrl != null) ...[
            const Divider(height: 32),
            Text('Photo après intervention', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            _NetworkPhoto(url: i.afterPhotoUrl!),
          ],
        ],
      ),
    );
  }
}

// Photos « avant » qu'on fait défiler, avec un compteur « 1/3 ».
class _PhotoCarousel extends StatefulWidget {
  final List<String> urls;

  const _PhotoCarousel({required this.urls});

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            itemCount: widget.urls.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (_, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _NetworkPhoto(url: widget.urls[index]),
            ),
          ),
        ),
        if (widget.urls.length > 1)
          Positioned(
            right: 8,
            bottom: 8,
            child: Chip(
              visualDensity: VisualDensity.compact,
              label: Text('${_page + 1}/${widget.urls.length}'),
            ),
          ),
      ],
    );
  }
}

// Image chargée depuis Supabase Storage, avec chargement et erreur.
class _NetworkPhoto extends StatelessWidget {
  final String url;

  const _NetworkPhoto({required this.url});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                height: 220,
                color: colors.surfaceContainerHighest,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              ),
        errorBuilder: (_, _, _) => Container(
          height: 220,
          color: colors.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const Text('Photo indisponible'),
        ),
      ),
    );
  }
}

// Une ligne d'information : icône, libellé et valeur.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing; // ex : badge « En retard »

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.labelMedium),
                Text(value, style: textTheme.bodyLarge),
              ],
            ),
          ),
          ?trailing, // ajouté seulement s'il n'est pas null
        ],
      ),
    );
  }
}

// Frise verticale des statuts. Pas d'historique en base : on déduit
// les étapes passées de la position du statut actuel dans le cycle.
class _StatusTimeline extends StatelessWidget {
  final String status;

  const _StatusTimeline({required this.status});

  @override
  Widget build(BuildContext context) {
    // Rejeté : le ticket s'arrête après « Soumis ».
    final steps = status == StatusRules.rejete
        ? const [StatusRules.soumis, StatusRules.rejete]
        : StatusRules.mainFlow;
    final current = steps.indexOf(status);

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineStep(
            status: steps[i],
            done: i < current,
            isCurrent: i == current,
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String status;
  final bool done;
  final bool isCurrent;
  final bool isLast;

  const _TimelineStep({
    required this.status,
    required this.done,
    required this.isCurrent,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final grey = Theme.of(context).colorScheme.outlineVariant;
    final reached = done || isCurrent;
    final color = reached ? StatusChip.color(status) : grey;
    final IconData icon = done
        ? Icons.check_circle
        : isCurrent
        ? Icons.radio_button_checked
        : Icons.radio_button_unchecked;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pastille + trait vertical vers l'étape suivante.
          Column(
            children: [
              Icon(icon, color: color, size: 24),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: done ? color : grey),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 16),
            child: Text(
              StatusChip.label(status),
              style: TextStyle(
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: reached ? null : grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
