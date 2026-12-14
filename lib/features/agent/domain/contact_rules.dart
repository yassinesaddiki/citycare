// Règles de contact de l'agent : peut-il appeler le citoyen ?
// Quel lien ouvrir pour l'appel (tel:) et pour l'itinéraire (Google Maps) ?
// Dart pur (pas de Flutter, pas de Supabase) : facile à tester.
import '../../auth/domain/profile.dart';
import '../../incidents/domain/incident.dart';

class ContactRules {
  // Appeler seulement si : téléphone renseigné + allow_calls activé
  // + ticket non anonyme. [reporter] est null si le profil est caché.
  static bool canCallCitizen(Incident incident, Profile? reporter) {
    if (incident.isAnonymous || reporter == null) return false;
    return reporter.phone.trim().isNotEmpty && reporter.allowCalls;
  }

  // Lien d'appel, ex : tel:0612345678 (espaces retirés).
  static Uri phoneUri(String phone) {
    return Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
  }

  // Itinéraire Google Maps vers le ticket : position GPS si connue,
  // sinon adresse saisie, sinon null (pas de bouton).
  static Uri? directionsUri(Incident incident) {
    String? destination;
    if (incident.latitude != null && incident.longitude != null) {
      destination = '${incident.latitude},${incident.longitude}';
    } else if (incident.address != null &&
        incident.address!.trim().isNotEmpty) {
      destination = incident.address!.trim();
    }
    if (destination == null) return null;
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    });
  }
}
