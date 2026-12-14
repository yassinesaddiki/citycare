// MapRepository : charge depuis Supabase les tickets à afficher sur la carte.
// La lecture des tickets ouverts est permise à tout utilisateur connecté
// par la RLS (supabase/policies_doublons.sql).
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../incidents/domain/incident.dart';
import '../../incidents/domain/status_rules.dart';

class MapRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  // Tickets ouverts qui ont une position GPS.
  Future<List<Incident>> fetchOpenIncidents() async {
    final rows = await _client
        .from('incidents')
        .select()
        .inFilter('status', StatusRules.openStatuses)
        .not('latitude', 'is', null)
        .not('longitude', 'is', null);
    return [for (final row in rows) Incident.fromMap(row)];
  }
}
