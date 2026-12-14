// DashboardRepository : charge les tickets pour le tableau de bord.
// On ne lit que les colonnes utiles aux statistiques (pas de description,
// pas d'auteur). La RLS (supabase/policies_analyste.sql) autorise
// l'analyste à lire tous les tickets, en lecture seule.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../incidents/domain/incident.dart';

class DashboardRepository {
  // Getter : le client n'est lu qu'à l'appel (permet un faux repository en test).
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Incident>> fetchAllIncidents() async {
    final rows = await _client
        .from('incidents')
        .select('code, category, status, created_at');
    return [for (final row in rows) Incident.fromMap(row)];
  }
}
