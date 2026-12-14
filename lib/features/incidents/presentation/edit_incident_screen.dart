// Écran « Modifier le signalement » : le citoyen change la description,
// l'urgence ou l'anonymat de son ticket (tant qu'il n'est ni clôturé
// ni rejeté). Renvoie true à l'écran précédent si l'enregistrement réussit.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/primary_button.dart';
import '../domain/incident.dart';
import 'my_incidents_provider.dart';

class EditIncidentScreen extends StatefulWidget {
  final Incident incident;

  const EditIncidentScreen({super.key, required this.incident});

  @override
  State<EditIncidentScreen> createState() => _EditIncidentScreenState();
}

class _EditIncidentScreenState extends State<EditIncidentScreen> {
  // Valeurs de départ = celles du ticket.
  late final TextEditingController _description = TextEditingController(
    text: widget.incident.description ?? '',
  );
  late String _urgency = widget.incident.urgency;
  late bool _isAnonymous = widget.incident.isAnonymous;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final error = await context.read<MyIncidentsProvider>().edit(
      widget.incident,
      description: _description.text,
      urgency: _urgency,
      isAnonymous: _isAnonymous,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Signalement modifié.')),
    );
    if (error == null) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<MyIncidentsProvider>().saving;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Modifier ${widget.incident.code}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _description,
            decoration: const InputDecoration(
              labelText: 'Description (facultatif)',
              alignLabelWithHint: true,
            ),
            maxLength: MyIncidentsProvider.maxDescription,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          Text('Urgence', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              for (final u in Incident.urgencies)
                ButtonSegment(value: u, label: Text(Incident.urgencyLabel(u))),
            ],
            selected: {_urgency},
            onSelectionChanged: (s) => setState(() => _urgency = s.first),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Signaler anonymement'),
            subtitle: const Text(
              'Votre nom ne sera visible que par l\'administration.',
            ),
            value: _isAnonymous,
            onChanged: (v) => setState(() => _isAnonymous = v),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Enregistrer',
            icon: Icons.save_outlined,
            loading: saving,
            onPressed: saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
