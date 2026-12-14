// Tests des règles de contact de l'agent (appel et itinéraire).
import 'package:citycare/features/agent/domain/contact_rules.dart';
import 'package:citycare/features/auth/domain/profile.dart';
import 'package:citycare/features/incidents/domain/incident.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ticket = Incident(code: 'CC-20261214-0001', category: 'eau');
  const anonymous = Incident(
    code: 'CC-20261214-0002',
    category: 'eau',
    isAnonymous: true,
  );
  const citizen = Profile(
    id: 'c1',
    fullName: 'Fatima',
    phone: '06 12 34 56 78',
    role: 'citoyen',
    allowCalls: true,
  );

  group('canCallCitizen', () {
    test('téléphone + allow_calls + non anonyme : oui', () {
      expect(ContactRules.canCallCitizen(ticket, citizen), isTrue);
    });

    test('ticket anonyme : non', () {
      expect(ContactRules.canCallCitizen(anonymous, citizen), isFalse);
    });

    test('appels non autorisés : non', () {
      const p = Profile(
        id: 'c1',
        fullName: 'F',
        phone: '0612',
        role: 'citoyen',
      );
      expect(ContactRules.canCallCitizen(ticket, p), isFalse);
    });

    test('sans téléphone : non', () {
      const p = Profile(
        id: 'c1',
        fullName: 'F',
        phone: ' ',
        role: 'citoyen',
        allowCalls: true,
      );
      expect(ContactRules.canCallCitizen(ticket, p), isFalse);
    });

    test('profil inconnu (caché par la RLS) : non', () {
      expect(ContactRules.canCallCitizen(ticket, null), isFalse);
    });
  });

  test('phoneUri retire les espaces', () {
    expect(
      ContactRules.phoneUri('06 12 34 56 78').toString(),
      'tel:0612345678',
    );
  });

  group('directionsUri', () {
    test('position GPS', () {
      const i = Incident(
        code: 'x',
        category: 'eau',
        latitude: 34.68,
        longitude: -1.91,
      );
      final uri = ContactRules.directionsUri(i)!;
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['destination'], '34.68,-1.91');
    });

    test('adresse saisie si pas de GPS', () {
      const i = Incident(code: 'x', category: 'eau', address: 'Bd Mohammed V');
      expect(
        ContactRules.directionsUri(i)!.queryParameters['destination'],
        'Bd Mohammed V',
      );
    });

    test('ni GPS ni adresse : null', () {
      expect(ContactRules.directionsUri(ticket), isNull);
    });
  });
}
