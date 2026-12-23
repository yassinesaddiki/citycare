// NewIncidentProvider (ChangeNotifier) : état du formulaire « Nouveau signalement ».
// Il garde les choix du citoyen, récupère la position GPS et envoie le ticket.
// Les méthodes renvoient null si tout va bien, sinon un message en français
// que l'écran affiche dans une SnackBar.
import 'dart:io';
import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/incident_repository.dart';
import '../domain/duplicate_rules.dart';
import '../domain/incident.dart';
import '../domain/ticket_code.dart';

class NewIncidentProvider extends ChangeNotifier {
  static const int maxPhotos = 3;
  static const int maxDescription = 500;

  final IncidentRepository _repository;

  NewIncidentProvider(this._repository);

  String? category;
  final List<XFile> photos = [];
  double? latitude;
  double? longitude;
  bool locating = false;
  bool useManualAddress = false;
  String address = '';
  String description = '';
  String urgency = Incident.normale;
  bool isAnonymous = false;
  bool sending = false;

  bool get hasGps => latitude != null && longitude != null;

  // Position valide : GPS obtenu, ou adresse saisie à la main.
  bool get hasLocation =>
      useManualAddress ? address.trim().isNotEmpty : hasGps;

  // Le bouton « Envoyer » n'est actif que si tout l'obligatoire est rempli.
  bool get canSubmit =>
      category != null && photos.isNotEmpty && hasLocation && !sending;

  void setCategory(String value) {
    category = value;
    notifyListeners();
  }

  void setUrgency(String value) {
    urgency = value;
    notifyListeners();
  }

  void setAnonymous(bool value) {
    isAnonymous = value;
    notifyListeners();
  }

  void setAddress(String value) {
    address = value;
    notifyListeners();
  }

  void setDescription(String value) {
    description = value;
  }

  void setManualAddress(bool value) {
    useManualAddress = value;
    notifyListeners();
  }

  // Ajoute une photo. Refuse la 4e avec un message.
  String? addPhoto(XFile file) {
    if (photos.length >= maxPhotos) {
      return 'Vous pouvez ajouter $maxPhotos photos au maximum.';
    }
    photos.add(file);
    notifyListeners();
    return null;
  }

  void removePhoto(int index) {
    photos.removeAt(index);
    notifyListeners();
  }

  // Récupère la position GPS en gérant le service et les permissions.
  // En cas d'échec, on bascule sur la saisie manuelle de l'adresse.
  Future<String?> locate() async {
    locating = true;
    notifyListeners();
    String? error;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        error = 'La localisation est désactivée. Activez-la ou saisissez '
            'l\'adresse.';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied) {
          error = 'Permission de localisation refusée. Saisissez l\'adresse.';
        } else if (permission == LocationPermission.deniedForever) {
          error = 'Localisation bloquée dans les réglages du téléphone. '
              'Saisissez l\'adresse.';
        } else {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20),
            ),
          );
          latitude = position.latitude;
          longitude = position.longitude;
          useManualAddress = false;
        }
      }
    } catch (_) {
      error = 'Position introuvable. Saisissez l\'adresse.';
    }
    if (error != null) useManualAddress = true;
    locating = false;
    notifyListeners();
    return error;
  }

  // Avant l'envoi : cherche un ticket ouvert de même catégorie à 50 m ou
  // moins. Seulement avec le GPS (une adresse saisie n'a pas de coordonnées).
  // En cas d'erreur réseau on renvoie null : l'envoi affichera l'erreur.
  Future<DuplicateMatch?> checkDuplicate() async {
    if (useManualAddress || !hasGps || category == null) return null;
    sending = true;
    notifyListeners();
    DuplicateMatch? match;
    try {
      final candidates = await _repository.fetchOpenNearby(
        category!,
        latitude!,
        longitude!,
      );
      match = DuplicateRules.findDuplicate(
        candidates: candidates,
        category: category!,
        latitude: latitude!,
        longitude: longitude!,
        userId: _repository.currentUserId,
      );
    } catch (_) {
      match = null;
    }
    sending = false;
    notifyListeners();
    return match;
  }

  // « Moi aussi » : +1 sur le compteur du ticket existant, sans créer
  // de nouveau ticket. Renvoie null si tout va bien, sinon un message.
  Future<String?> meToo(Incident incident) async {
    sending = true;
    notifyListeners();
    String? error;
    try {
      await _repository.addMeToo(incident);
    } on IncidentAlreadyChangedException {
      error = 'Ce ticket vient de changer. Réessayez.';
    } on SocketException {
      error = 'Pas de connexion internet.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    sending = false;
    notifyListeners();
    return error;
  }

  // Envoie le signalement : photos dans le Storage, puis ligne "incidents".
  // Renvoie (code, null) si tout va bien, sinon (null, message d'erreur).
  Future<(String?, String?)> submit({Random? random}) async {
    if (!canSubmit) return (null, 'Formulaire incomplet.');
    final rng = random ?? Random();
    sending = true;
    notifyListeners();

    String? code;
    String? error;
    try {
      code = generateTicketCode(DateTime.now(), rng);
      final urls = <String>[];
      for (var i = 0; i < photos.length; i++) {
        urls.add(await _repository.uploadPhoto(code, i + 1, photos[i]));
      }
      final text = description.trim();
      final incident = Incident(
        code: code,
        category: category!,
        description: text.isEmpty ? null : text,
        urgency: urgency,
        latitude: useManualAddress ? null : latitude,
        longitude: useManualAddress ? null : longitude,
        address: useManualAddress ? address.trim() : null,
        photoUrls: urls,
        isAnonymous: isAnonymous,
        reporterId: _repository.currentUserId,
      );
      try {
        await _repository.insertIncident(incident);
      } on PostgrestException catch (e) {
        // 23505 = code déjà utilisé (très rare) : on réessaie une fois
        // avec un nouveau code. Les photos gardent leur URL.
        if (e.code != '23505') rethrow;
        code = generateTicketCode(DateTime.now(), rng);
        await _repository.insertIncident(Incident.fromMap({
          ...incident.toMap(),
          'code': code,
        }));
      }
    } on SocketException {
      error = 'Pas de connexion internet.';
    } on StorageException {
      error = 'Échec de l\'envoi des photos. Réessayez.';
    } on PostgrestException {
      error = 'Impossible d\'enregistrer le signalement. Réessayez.';
    } catch (_) {
      error = 'Une erreur est survenue. Réessayez.';
    }
    sending = false;
    notifyListeners();
    return error == null ? (code, null) : (null, error);
  }
}
