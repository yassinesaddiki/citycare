// Tests de la feature agent avec un faux repository (sans Supabase) :
// chaque action passe par StatusRules avant d'appeler le serveur,
// et « résoudre » exige la photo « après ».
import 'dart:io';

import 'package:citycare/features/agent/data/agent_repository.dart';
import 'package:citycare/features/agent/presentation/tasks_provider.dart';
import 'package:citycare/features/auth/domain/profile.dart';
import 'package:citycare/features/incidents/data/incident_repository.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_repository.dart';

import 'package:image_picker/image_picker.dart';

// Faux repository : tickets en mémoire, trace des envois et mises à jour.
class FakeAgentRepository extends AgentRepository {
  final Map<String, List<Incident>> byStatus;
  final Map<String, Profile> profiles;
  final List<String> uploads = [];
  final List<Map<String, dynamic>> updates = [];
  Object? failure;

  FakeAgentRepository({this.byStatus = const {}, this.profiles = const {}});

  @override
  Future<List<Incident>> fetchMyTasks(String status) async {
    if (failure != null) throw failure!;
    return [...?byStatus[status]];
  }

  @override
  Future<Profile?> fetchReporter(String reporterId) async =>
      profiles[reporterId];

  @override
  Future<String> uploadAfterPhoto(String code, XFile file) async {
    if (failure != null) throw failure!;
    uploads.add(code);
    return 'https://exemple.test/$code/apres.jpg';
  }

  @override
  Future<void> updateIncident(
    String id,
    String fromStatus,
    Map<String, dynamic> values,
  ) async {
    if (failure != null) throw failure!;
    updates.add({'id': id, 'from': fromStatus, ...values});
  }
}

Incident ticket(String id, String status, {bool anonymous = false}) => Incident(
  id: id,
  code: 'CC-20261214-000$id',
  category: 'eau',
  status: status,
  reporterId: 'citoyen-1',
  agentId: 'agent-a',
  isAnonymous: anonymous,
);

void main() {
  late FakeAgentRepository repo;
  late TasksProvider tasks;
  late FakeNotificationRepository notifs;
  final photo = XFile('apres.jpg');

  setUp(() async {
    repo = FakeAgentRepository(
      byStatus: {
        'assigne': [ticket('1', 'assigne'), ticket('2', 'assigne')],
        'en_cours': [ticket('3', 'en_cours')],
      },
      profiles: {
        'citoyen-1': const Profile(
          id: 'citoyen-1',
          fullName: 'Fatima',
          phone: '0612345678',
          role: 'citoyen',
          allowCalls: true,
        ),
      },
    );
    notifs = FakeNotificationRepository();
    tasks = TasksProvider(repo, notifications: notifs);
    await tasks.load();
  });

  test('charge l\'onglet « À faire »', () {
    expect(tasks.incidents.map((i) => i.id), ['1', '2']);
  });

  test('démarrer un ticket assigné', () async {
    final error = await tasks.start(tasks.incidents.first);
    expect(error, isNull);
    expect(repo.updates.single, {
      'id': '1',
      'from': 'assigne',
      'status': 'en_cours',
    });
    expect(tasks.incidents.map((i) => i.id), ['2']); // a quitté l'onglet
    // L'auteur est prévenu que l'intervention a commencé.
    expect(notifs.inserted.single.userId, 'citoyen-1');
    expect(notifs.inserted.single.body, contains('en train de traiter'));
  });

  test('démarrer un ticket déjà en cours : refusé', () async {
    final error = await tasks.start(ticket('3', 'en_cours'));
    expect(error, 'Action impossible pour ce ticket.');
    expect(repo.updates, isEmpty);
  });

  test('résoudre un ticket assigné (pas démarré) : refusé', () async {
    final error = await tasks.resolve(tasks.incidents.first, photo);
    expect(error, 'Action impossible pour ce ticket.');
    expect(repo.uploads, isEmpty);
  });

  test('résoudre sans photo « après » : refusé, rien envoyé', () async {
    tasks.setTab('en_cours');
    await Future<void>.delayed(Duration.zero);
    final error = await tasks.resolve(tasks.incidents.single, null);
    expect(error, contains('photo « après »'));
    expect(repo.uploads, isEmpty);
    expect(repo.updates, isEmpty);
  });

  test('résoudre avec photo : envoi puis statut resolu', () async {
    tasks.setTab('en_cours');
    await Future<void>.delayed(Duration.zero);
    final error = await tasks.resolve(tasks.incidents.single, photo);
    expect(error, isNull);
    expect(repo.uploads, ['CC-20261214-0003']);
    expect(repo.updates.single, {
      'id': '3',
      'from': 'en_cours',
      'status': 'resolu',
      'after_photo_url': 'https://exemple.test/CC-20261214-0003/apres.jpg',
    });
    expect(tasks.incidents, isEmpty);
  });

  test('ticket déjà changé : message clair', () async {
    repo.failure = IncidentAlreadyChangedException();
    final error = await tasks.start(tasks.incidents.first);
    expect(error, contains('déjà changé'));
    expect(tasks.incidents.length, 2);
    expect(tasks.saving, false);
  });

  test('sans réseau au chargement', () async {
    repo.failure = const SocketException('off');
    await tasks.load();
    expect(tasks.error, 'Pas de connexion internet.');
  });

  test('auteur : chargé si non anonyme, jamais si anonyme', () async {
    expect(
      (await tasks.fetchReporter(ticket('1', 'assigne')))?.fullName,
      'Fatima',
    );
    expect(
      await tasks.fetchReporter(ticket('1', 'assigne', anonymous: true)),
      isNull,
    );
  });
}
