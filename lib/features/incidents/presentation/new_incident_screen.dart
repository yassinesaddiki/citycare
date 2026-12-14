// Écran « Nouveau signalement » : un seul formulaire avec catégorie,
// 1 à 3 photos, position (GPS ou adresse), description, urgence, anonymat.
// L'état est dans NewIncidentProvider ; l'écran ne fait qu'afficher.
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/incident_repository.dart';
import '../domain/incident.dart';
import 'duplicate_dialog.dart';
import 'incident_sent_screen.dart';
import 'new_incident_provider.dart';

class NewIncidentScreen extends StatelessWidget {
  const NewIncidentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider local : le formulaire repart à zéro à chaque ouverture.
    return ChangeNotifierProvider(
      create: (_) => NewIncidentProvider(IncidentRepository()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Nouveau signalement')),
        body: const _NewIncidentForm(),
      ),
    );
  }
}

class _NewIncidentForm extends StatelessWidget {
  const _NewIncidentForm();

  void _showError(BuildContext context, String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Ouvre la caméra ou la galerie (qualité 70 pour alléger l'envoi).
  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    final form = context.read<NewIncidentProvider>();
    try {
      final file =
          await ImagePicker().pickImage(source: source, imageQuality: 70);
      if (file == null || !context.mounted) return;
      _showError(context, form.addPhoto(file));
    } catch (_) {
      if (context.mounted) {
        _showError(context, 'Impossible d\'ouvrir la caméra ou la galerie.');
      }
    }
  }

  Future<void> _locate(BuildContext context) async {
    final error = await context.read<NewIncidentProvider>().locate();
    if (context.mounted) _showError(context, error);
  }

  Future<void> _submit(BuildContext context) async {
    final form = context.read<NewIncidentProvider>();

    // 1. Doublon possible ? On le propose AVANT d'envoyer les photos.
    final match = await form.checkDuplicate();
    if (!context.mounted) return;
    if (match != null) {
      final choice = await showDuplicateDialog(context, match);
      if (!context.mounted || choice == null) return; // annulé
      if (choice == DuplicateChoice.meToo) {
        final error = await form.meToo(match.incident);
        if (!context.mounted) return;
        if (error != null) {
          _showError(context, error);
        } else {
          _showError(context,
              'Merci ! Votre soutien a été ajouté au ticket ${match.incident.code}.');
          Navigator.pop(context);
        }
        return;
      }
    }

    // 2. Pas de doublon (ou « C'est un autre problème ») : on crée le ticket.
    final (code, error) = await form.submit();
    if (!context.mounted) return;
    if (code != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => IncidentSentScreen(code: code)),
      );
    } else {
      _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<NewIncidentProvider>();
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Catégorie
        Text('Catégorie *', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in CategoryIcon.all)
              ChoiceChip(
                avatar: Icon(CategoryIcon.icon(c),
                    color: CategoryIcon.color(c), size: 18),
                label: Text(CategoryIcon.label(c)),
                selected: form.category == c,
                onSelected: (_) => form.setCategory(c),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // 2. Photos
        Text(
          'Photos * (${form.photos.length}/${NewIncidentProvider.maxPhotos})',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(context, ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Caméra'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(context, ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galerie'),
              ),
            ),
          ],
        ),
        if (form.photos.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < form.photos.length; i++)
                _PhotoThumb(
                  file: form.photos[i],
                  onRemove: () => form.removePhoto(i),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),

        // 3. Position
        Text('Position *', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (!form.useManualAddress) ...[
          OutlinedButton.icon(
            onPressed: form.locating ? null : () => _locate(context),
            icon: form.locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(form.hasGps
                ? 'Position : ${form.latitude!.toStringAsFixed(5)}, '
                    '${form.longitude!.toStringAsFixed(5)}'
                : 'Utiliser ma position GPS'),
          ),
          TextButton(
            onPressed: () => form.setManualAddress(true),
            child: const Text('Saisir l\'adresse manuellement'),
          ),
        ] else ...[
          TextFormField(
            initialValue: form.address,
            decoration: const InputDecoration(
              labelText: 'Adresse',
              hintText: 'Ex : Boulevard Mohammed V, Oujda',
              prefixIcon: Icon(Icons.place_outlined),
            ),
            onChanged: form.setAddress,
          ),
          TextButton(
            onPressed: () => _locate(context),
            child: const Text('Utiliser plutôt le GPS'),
          ),
        ],
        const SizedBox(height: 16),

        // 4. Description (facultative)
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Description (facultatif)',
            alignLabelWithHint: true,
          ),
          maxLength: NewIncidentProvider.maxDescription,
          maxLines: 4,
          onChanged: form.setDescription,
        ),
        const SizedBox(height: 16),

        // 5. Urgence ressentie
        Text('Urgence', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            for (final u in Incident.urgencies)
              ButtonSegment(value: u, label: Text(Incident.urgencyLabel(u))),
          ],
          selected: {form.urgency},
          onSelectionChanged: (s) => form.setUrgency(s.first),
        ),
        const SizedBox(height: 8),

        // 6. Anonymat
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Signaler anonymement'),
          subtitle: const Text('Votre nom ne sera visible que par '
              'l\'administration.'),
          value: form.isAnonymous,
          onChanged: form.setAnonymous,
        ),
        const SizedBox(height: 16),

        PrimaryButton(
          label: 'Envoyer',
          icon: Icons.send,
          loading: form.sending,
          onPressed: form.canSubmit ? () => _submit(context) : null,
        ),
      ],
    );
  }
}

// Vignette d'une photo choisie, avec un bouton pour la retirer.
class _PhotoThumb extends StatelessWidget {
  final XFile file;
  final VoidCallback onRemove;

  const _PhotoThumb({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(File(file.path),
                width: 96, height: 96, fit: BoxFit.cover),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              iconSize: 18,
              tooltip: 'Retirer',
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}
