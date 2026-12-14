// Tests de la feature incidents : code ticket, modèle Incident et
// formulaire NewIncidentProvider (avec un faux repository, sans Supabase).
import 'dart:math';

import 'package:citycare/features/incidents/data/incident_repository.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:citycare/features/incidents/domain/ticket_code.dart';
import 'package:citycare/features/incidents/presentation/new_incident_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

// Faux repository : garde en mémoire les photos et tickets « envoyés ».
class FakeIncidentRepository extends IncidentRepository {
  final List<String> uploaded = [];
  final List<Incident> inserted = [];
  List<Incident> nearby = [];
  final List<Incident> meToos = [];
  bool meTooChanged = false;

  @override
  String? get currentUserId => 'user-1';

  @override
  Future<String> uploadPhoto(String code, int index, XFile file) async {
    final path = '$code/photo_$index.jpg';
    uploaded.add(path);
    return 'https://exemple/$path';
  }

  @override
  Future<void> insertIncident(Incident incident) async {
    inserted.add(incident);
  }

  @override
  Future<List<Incident>> fetchOpenNearby(
    String category,
    double latitude,
    double longitude,
  ) async => nearby;

  @override
  Future<void> addMeToo(Incident incident) async {
    if (meTooChanged) throw IncidentAlreadyChangedException();
    meToos.add(incident);
  }
}

void main() {
  group('generateTicketCode', () {
    test('respecte le format CC-AAAAMMJJ-XXXX', () {
      final code = generateTicketCode(DateTime(2026, 12, 3), Random(1));
      expect(code, matches(RegExp(r'^CC-20261203-\d{4}$')));
    });

    test('complète avec des zéros', () {
      for (var seed = 0; seed < 50; seed++) {
        final code = generateTicketCode(DateTime(2026, 1, 9), Random(seed));
        expect(code.length, 'CC-20260109-0000'.length);
      }
    });
  });

  group('Incident', () {
    test('fromMap puis toMap garde les valeurs', () {
      final incident = Incident.fromMap({
        'id': 'abc',
        'code': 'CC-20261213-4821',
        'category': 'eau',
        'description': 'Fuite',
        'urgency': 'haute',
        'status': 'soumis',
        'latitude': 34.68,
        'longitude': -1.91,
        'address': null,
        'photo_urls': ['u1', 'u2'],
        'is_anonymous': true,
        'reporter_id': 'user-1',
        'me_too_count': 2,
        'priority': 'haute',
        'subcategory': 'Fuite d\'eau',
        'created_at': '2026-12-13T10:00:00Z',
      });
      expect(incident.photoUrls, ['u1', 'u2']);
      expect(incident.priority, 'haute');
      expect(incident.subcategory, 'Fuite d\'eau');
      expect(incident.createdAt, DateTime.utc(2026, 12, 13, 10));
      final map = incident.toMap();
      expect(map['code'], 'CC-20261213-4821');
      expect(map['is_anonymous'], true);
      expect(map['latitude'], 34.68);
      expect(map.containsKey('id'), false);
    });

    test('valeurs par défaut si colonnes vides', () {
      final incident = Incident.fromMap({'code': 'C', 'category': 'autre'});
      expect(incident.urgency, Incident.normale);
      expect(incident.status, 'soumis');
      expect(incident.photoUrls, isEmpty);
      expect(incident.latitude, isNull);
    });

    test('libellé urgence', () {
      expect(Incident.urgencyLabel('haute'), 'Urgente');
    });
  });

  group('NewIncidentProvider', () {
    late FakeIncidentRepository repo;
    late NewIncidentProvider form;

    setUp(() {
      repo = FakeIncidentRepository();
      form = NewIncidentProvider(repo);
    });

    test('Envoyer inactif tant que le formulaire est incomplet', () {
      expect(form.canSubmit, false);
      form.setCategory('voirie');
      form.addPhoto(XFile('a.jpg'));
      expect(form.canSubmit, false); // pas encore de position
      form.setManualAddress(true);
      form.setAddress('  ');
      expect(form.canSubmit, false); // adresse vide
      form.setAddress('Rue de Taza');
      expect(form.canSubmit, true);
    });

    test('la 4e photo est refusée', () {
      for (var i = 0; i < 3; i++) {
        expect(form.addPhoto(XFile('$i.jpg')), isNull);
      }
      expect(form.addPhoto(XFile('3.jpg')), isNotNull);
      expect(form.photos.length, 3);
    });

    test('submit envoie les photos puis insère le ticket', () async {
      form.setCategory('eau');
      form.addPhoto(XFile('a.jpg'));
      form.addPhoto(XFile('b.jpg'));
      form.setManualAddress(true);
      form.setAddress('Bd Mohammed V');
      form.setDescription('  Fuite importante  ');
      form.setUrgency(Incident.haute);
      form.setAnonymous(true);

      final (code, error) = await form.submit(random: Random(42));

      expect(error, isNull);
      expect(code, matches(RegExp(r'^CC-\d{8}-\d{4}$')));
      expect(repo.uploaded, ['$code/photo_1.jpg', '$code/photo_2.jpg']);
      final saved = repo.inserted.single;
      expect(saved.code, code);
      expect(saved.reporterId, 'user-1');
      expect(saved.photoUrls.length, 2);
      expect(saved.address, 'Bd Mohammed V');
      expect(saved.latitude, isNull);
      expect(saved.description, 'Fuite importante');
      expect(saved.urgency, 'haute');
      expect(saved.isAnonymous, true);
      expect(form.sending, false);
    });

    group('doublons', () {
      // Ticket ouvert d'un autre citoyen, à ~11 m de la position du formulaire.
      const existing = Incident(
        id: 'ex-1',
        code: 'CC-20261213-1111',
        category: 'eclairage',
        latitude: 34.6815,
        longitude: -1.9086,
        reporterId: 'autre',
        meTooCount: 1,
      );

      void fillWithGps() {
        form.setCategory('eclairage');
        form.addPhoto(XFile('a.jpg'));
        form.latitude = 34.6814;
        form.longitude = -1.9086;
      }

      test('propose le ticket proche de même catégorie', () async {
        fillWithGps();
        repo.nearby = [existing];
        final match = await form.checkDuplicate();
        expect(match!.incident.code, existing.code);
        expect(form.sending, false);
      });

      test('aucun doublon si rien autour', () async {
        fillWithGps();
        expect(await form.checkDuplicate(), isNull);
      });

      test('adresse saisie : pas de recherche de doublon', () async {
        fillWithGps();
        repo.nearby = [existing];
        form.setManualAddress(true);
        form.setAddress('Rue de Taza');
        expect(await form.checkDuplicate(), isNull);
      });

      test('Moi aussi : soutien ajouté, aucun ticket créé', () async {
        fillWithGps();
        expect(await form.meToo(existing), isNull);
        expect(repo.meToos.single.id, 'ex-1');
        expect(repo.inserted, isEmpty);
        expect(repo.uploaded, isEmpty);
      });

      test('Moi aussi sur un ticket qui a changé : message', () async {
        repo.meTooChanged = true;
        expect(await form.meToo(existing), isNotNull);
        expect(form.sending, false);
      });
    });
  });
}
