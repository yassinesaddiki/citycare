// Carte publique : tickets ouverts placés sur un fond OpenStreetMap
// (flutter_map). Un marqueur par ticket, coloré selon la catégorie.
// Toucher un marqueur ouvre le détail du ticket.
// L'écran détail n'affiche pas le nom de l'auteur : l'anonymat est respecté.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../incidents/domain/incident.dart';
import '../../incidents/presentation/incident_detail_screen.dart';
import '../data/map_repository.dart';
import '../domain/map_rules.dart';
import 'map_provider.dart';

class PublicMapScreen extends StatelessWidget {
  const PublicMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MapProvider(MapRepository())..load(),
      child: const _PublicMap(),
    );
  }
}

class _PublicMap extends StatelessWidget {
  const _PublicMap();

  Future<void> _refresh(BuildContext context) async {
    final provider = context.read<MapProvider>();
    await provider.load();
    if (provider.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  void _openDetail(BuildContext context, Incident incident) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IncidentDetailScreen(incident: incident),
      ),
    );
  }

  // Lien de l'attribution OpenStreetMap (obligatoire pour utiliser les tuiles).
  Future<void> _openOsmCopyright(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse('https://www.openstreetmap.org/copyright'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir le lien.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();

    // Premier chargement.
    if (provider.loading && provider.incidents.isEmpty) {
      return const LoadingView(message: 'Chargement de la carte…');
    }

    // Erreur sans données : message + bouton Réessayer.
    if (provider.error != null && provider.incidents.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(icon: Icons.cloud_off, message: provider.error!),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    return Stack(
      children: [
        FlutterMap(
          options: const MapOptions(
            initialCenter: LatLng(
              MapRules.oujdaLatitude,
              MapRules.oujdaLongitude,
            ),
            initialZoom: MapRules.initialZoom,
          ),
          children: [
            // Fond de carte OpenStreetMap.
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ma.ump.fso.citycare',
            ),
            // Un marqueur par ticket ouvert.
            MarkerLayer(
              markers: [
                for (final incident in provider.incidents)
                  Marker(
                    point: LatLng(incident.latitude!, incident.longitude!),
                    width: 40,
                    height: 40,
                    child: _IncidentMarker(
                      incident: incident,
                      onTap: () => _openDetail(context, incident),
                    ),
                  ),
              ],
            ),
            // Attribution toujours visible en bas à droite ; un tap ouvre
            // la page des droits d'OpenStreetMap.
            SimpleAttributionLayer(
              builder: (context) => GestureDetector(
                onTap: () => _openOsmCopyright(context),
                child: const Text(
                  '© Contributeurs OpenStreetMap',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        ),

        // Aucun ticket : petit message par-dessus la carte.
        if (provider.incidents.isEmpty)
          const Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Aucun ticket ouvert à afficher pour le moment.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

        // Bouton Actualiser.
        Positioned(
          right: 12,
          bottom: 48,
          child: FloatingActionButton.small(
            heroTag: 'carte_actualiser',
            tooltip: 'Actualiser',
            onPressed: provider.loading ? null : () => _refresh(context),
            child: provider.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ),
      ],
    );
  }
}

// Marqueur : rond de la couleur de la catégorie, avec son icône.
class _IncidentMarker extends StatelessWidget {
  final Incident incident;
  final VoidCallback onTap;

  const _IncidentMarker({required this.incident, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${CategoryIcon.label(incident.category)} ${incident.code}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: CategoryIcon.color(incident.category),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4),
            ],
          ),
          child: Icon(
            CategoryIcon.icon(incident.category),
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}
