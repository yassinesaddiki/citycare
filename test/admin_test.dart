// Tests de la feature admin avec un faux repository (sans Supabase) :
// chaque action passe par StatusRules avant d'appeler le serveur.
import 'dart:io';

import 'package:citycare/features/admin/data/admin_repository.dart';
import 'package:citycare/features/admin/presentation/inbox_provider.dart';
import 'package:citycare/features/admin/presentation/users_provider.dart';
import 'package:citycare/features/auth/domain/profile.dart';
import 'package:citycare/features/incidents/data/incident_repository.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_repository.dart';

// Faux repository : tickets en mémoire, et trace des mises à jour.
class FakeAdminRepository extends AdminRepository {
  final Map<String, List<Incident>> byStatus;
  final List<Profile> profiles;
  final List<Map<String, dynamic>> updates = [];
  Object? failure;

  FakeAdminRepository({this.byStatus = const {}, this.profiles = const []});

  @override
  Future<List<Incident>> fetchIncidentsByStatus(String status) async {
    if (failure != null) throw failure!;
    return [...?byStatus[status]];
  }

  @override
  Future<List<Profile>> fetchAgents() async =>
      profiles.where((p) => p.role == Profile.agent).toList();

  @override
  Future<List<Profile>> fetchProfiles() async {
    if (failure != null) throw failure!;
    return [...profiles];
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

  @override
  Future<void> updateRole(String userId, String role) async {
    if (failure != null) throw failure!;
    updates.add({'id': userId, 'role': role});
  }
}

Incident ticket(String id, String status) => Incident(
  id: id,
  code: 'CC-20261214-000$id',
  category: 'eau',
  status: status,
  reporterId: 'citoyen-1',
);

void main() {
  group('InboxProvider', () {
    late FakeAdminRepository repo;
    late InboxProvider inbox;
    late FakeNotificationRepository notifs;

    setUp(() async {
      repo = FakeAdminRepository(
        byStatus: {
          'soumis': [ticket('1', 'soumis'), ticket('2', 'soumis')],
          'valide': [ticket('3', 'valide')],
          'assigne': [
            Incident(
              id: '4',
              code: 'CC-20261214-0004',
              category: 'voirie',
              status: 'assigne',
              agentId: 'agent-a',
            ),
          ],
        },
      );
      notifs = FakeNotificationRepository();
      inbox = InboxProvider(repo, notifications: notifs);
      await inbox.load();
    });

    test('charge l\'onglet « À valider »', () {
      expect(inbox.incidents.map((i) => i.id), ['1', '2']);
    });

    test('valider un ticket soumis (sous-catégorie + priorité)', () async {
      final error = await inbox.validate(
        inbox.incidents.first,
        subcategory: 'Fuite d\'eau',
        priority: 'critique',
      );
      expect(error, isNull);
      expect(repo.updates.single, {
        'id': '1',
        'from': 'soumis',
        'status': 'valide',
        'subcategory': 'Fuite d\'eau',
        'priority': 'critique',
      });
      expect(inbox.incidents.map((i) => i.id), ['2']); // a quitté l'onglet
      // L'auteur est prévenu.
      expect(notifs.inserted.single.userId, 'citoyen-1');
      expect(notifs.inserted.single.body, contains('validé'));
    });

    test('assigner : auteur et agent prévenus', () async {
      inbox.setTab('valide');
      await Future<void>.delayed(Duration.zero);
      await inbox.assign(inbox.incidents.single, 'agent-a');
      expect(notifs.inserted.map((n) => n.userId), ['citoyen-1', 'agent-a']);
    });

    test('échec des notifications : l\'action reste réussie', () async {
      notifs.failInsert = true;
      final error = await inbox.reject(inbox.incidents.first, 'doublon');
      expect(error, isNull);
      expect(repo.updates.single['status'], 'rejete');
    });

    test('action refusée : aucune notification', () async {
      await inbox.reject(inbox.incidents.first, null);
      expect(notifs.inserted, isEmpty);
    });

    test('valider sans sous-catégorie valide : refusé, rien envoyé', () async {
      final t = inbox.incidents.first; // catégorie « eau »
      expect(
        await inbox.validate(t, subcategory: null, priority: 'haute'),
        'Choisissez une sous-catégorie.',
      );
      expect(
        await inbox.validate(t, subcategory: 'Nid-de-poule', priority: 'haute'),
        'Choisissez une sous-catégorie.',
      );
      expect(repo.updates, isEmpty);
    });

    test('valider sans priorité valide : refusé, rien envoyé', () async {
      final error = await inbox.validate(
        inbox.incidents.first,
        subcategory: 'Fuite d\'eau',
        priority: 'urgente',
      );
      expect(error, 'Choisissez une priorité.');
      expect(repo.updates, isEmpty);
    });

    test('rejet sans motif refusé, rien envoyé', () async {
      expect(await inbox.reject(inbox.incidents.first, null), isNotNull);
      expect(await inbox.reject(inbox.incidents.first, 'nimporte'), isNotNull);
      expect(repo.updates, isEmpty);
    });

    test('rejet avec motif', () async {
      final error = await inbox.reject(inbox.incidents.first, 'doublon');
      expect(error, isNull);
      expect(repo.updates.single['status'], 'rejete');
      expect(repo.updates.single['reject_reason'], 'doublon');
    });

    test('assigner un ticket soumis : refusé par status_rules', () async {
      final error = await inbox.assign(inbox.incidents.first, 'agent-a');
      expect(error, 'Action impossible pour ce ticket.');
      expect(repo.updates, isEmpty);
    });

    test('assigner un ticket validé', () async {
      inbox.setTab('valide');
      await Future<void>.delayed(Duration.zero);
      final error = await inbox.assign(inbox.incidents.single, 'agent-a');
      expect(error, isNull);
      expect(repo.updates.single['status'], 'assigne');
      expect(repo.updates.single['agent_id'], 'agent-a');
      expect(inbox.incidents, isEmpty);
    });

    test('réassigner : le ticket reste dans « Assignés »', () async {
      inbox.setTab('assigne');
      await Future<void>.delayed(Duration.zero);
      final error = await inbox.assign(inbox.incidents.single, 'agent-b');
      expect(error, isNull);
      expect(repo.updates.single['from'], 'assigne');
      expect(inbox.incidents.length, 1);
    });

    test('ticket déjà traité : message clair', () async {
      repo.failure = IncidentAlreadyChangedException();
      final error = await inbox.validate(
        inbox.incidents.first,
        subcategory: 'Fuite d\'eau',
        priority: 'haute',
      );
      expect(error, contains('déjà été traité'));
      expect(inbox.incidents.length, 2);
      expect(inbox.saving, false);
    });

    test('sans réseau au chargement', () async {
      repo.failure = const SocketException('off');
      await inbox.load();
      expect(inbox.error, 'Pas de connexion internet.');
    });
  });

  group('UsersProvider', () {
    test('changer un rôle met à jour la liste', () async {
      final repo = FakeAdminRepository(
        profiles: [
          const Profile(id: 'u1', fullName: 'Sara', phone: '', role: 'citoyen'),
        ],
      );
      final users = UsersProvider(repo);
      await users.load();
      final error = await users.changeRole(users.profiles.first, 'agent');
      expect(error, isNull);
      expect(repo.updates.single, {'id': 'u1', 'role': 'agent'});
      expect(users.profiles.first.role, 'agent');
    });

    test('rôle inconnu refusé', () async {
      final repo = FakeAdminRepository(
        profiles: [
          const Profile(id: 'u1', fullName: 'Sara', phone: '', role: 'citoyen'),
        ],
      );
      final users = UsersProvider(repo);
      await users.load();
      expect(await users.changeRole(users.profiles.first, 'chef'), isNotNull);
      expect(repo.updates, isEmpty);
    });

    test('libellés des rôles', () {
      expect(Profile.roleLabel('admin'), 'Administrateur');
      expect(Profile.roles.length, 4);
    });
  });
}
