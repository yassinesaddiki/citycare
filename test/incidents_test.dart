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
        'created_at': '2026-12-13T10:00:00Z',
      });
      expect(incident.photoUrls, ['u1', 'u2']);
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
  });
}
