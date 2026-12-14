// Tests des règles de statut (domain/status_rules.dart).
import 'package:citycare/features/auth/domain/profile.dart';
import 'package:citycare/features/incidents/domain/status_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const citoyen = Profile.citoyen;
  const agent = Profile.agent;
  const admin = Profile.admin;
  const analyste = Profile.analyste;

  group('canTransition : cycle normal', () {
    test('admin valide, assigne et rejette', () {
      expect(StatusRules.canTransition('soumis', 'valide', admin), true);
      expect(StatusRules.canTransition('valide', 'assigne', admin), true);
      expect(StatusRules.canTransition('soumis', 'rejete', admin), true);
      expect(StatusRules.canTransition('valide', 'rejete', admin), true);
    });

    test('agent commence puis résout', () {
      expect(StatusRules.canTransition('assigne', 'en_cours', agent), true);
      expect(StatusRules.canTransition('en_cours', 'resolu', agent), true);
    });

    test('citoyen confirme la résolution', () {
      expect(StatusRules.canTransition('resolu', 'cloture', citoyen), true);
    });

    test('citoyen clôture un ticket ouvert signalé par erreur', () {
      for (final s in StatusRules.openStatuses) {
        expect(StatusRules.canTransition(s, 'cloture', citoyen), true,
            reason: s);
      }
    });

    test('réassignation : admin seulement', () {
      expect(StatusRules.canTransition('assigne', 'assigne', admin), true);
      expect(StatusRules.canTransition('assigne', 'assigne', agent), false);
    });
  });

  group('canTransition : refus', () {
    test('mauvais rôle', () {
      expect(StatusRules.canTransition('soumis', 'valide', citoyen), false);
      expect(StatusRules.canTransition('soumis', 'valide', agent), false);
      expect(StatusRules.canTransition('assigne', 'en_cours', admin), false);
      expect(StatusRules.canTransition('en_cours', 'resolu', citoyen), false);
      expect(StatusRules.canTransition('resolu', 'cloture', agent), false);
    });

    test('l\'analyste ne change jamais un statut', () {
      for (final from in StatusRules.mainFlow) {
        expect(StatusRules.nextStatuses(from, analyste), isEmpty);
      }
    });

    test('pas de saut d\'étape ni de retour en arrière', () {
      expect(StatusRules.canTransition('soumis', 'assigne', admin), false);
      expect(StatusRules.canTransition('soumis', 'resolu', agent), false);
      expect(StatusRules.canTransition('en_cours', 'assigne', admin), false);
      expect(StatusRules.canTransition('assigne', 'rejete', admin), false);
    });

    test('cloture et rejete sont définitifs', () {
      for (final role in [citoyen, agent, admin]) {
        expect(StatusRules.nextStatuses('cloture', role), isEmpty);
        expect(StatusRules.nextStatuses('rejete', role), isEmpty);
      }
    });

    test('statut inconnu', () {
      expect(StatusRules.canTransition('inconnu', 'valide', admin), false);
    });
  });

  test('nextStatuses donne les boutons de chaque rôle', () {
    expect(StatusRules.nextStatuses('soumis', admin), ['valide', 'rejete']);
    expect(StatusRules.nextStatuses('assigne', agent), ['en_cours']);
    expect(StatusRules.nextStatuses('assigne', admin), ['assigne']);
    expect(StatusRules.nextStatuses('en_cours', citoyen), ['cloture']);
  });

  test('isOpen / isFinal', () {
    expect(StatusRules.isOpen('en_cours'), true);
    expect(StatusRules.isOpen('resolu'), false);
    expect(StatusRules.isFinal('rejete'), true);
    expect(StatusRules.isFinal('resolu'), false);
  });

  test('motif de rejet et photo après', () {
    expect(StatusRules.requiresRejectReason('rejete'), true);
    expect(StatusRules.requiresRejectReason('cloture'), false);
    expect(StatusRules.requiresAfterPhoto('resolu'), true);
    expect(StatusRules.requiresAfterPhoto('en_cours'), false);
  });

  test('droits du citoyen : modifier et supprimer', () {
    expect(StatusRules.citizenCanEdit('resolu'), true);
    expect(StatusRules.citizenCanEdit('cloture'), false);
    expect(StatusRules.citizenCanEdit('rejete'), false);
    expect(StatusRules.citizenCanDelete('soumis'), true);
    expect(StatusRules.citizenCanDelete('valide'), true);
    expect(StatusRules.citizenCanDelete('assigne'), false);
  });

  test('motifs de rejet et libellés', () {
    expect(StatusRules.rejectReasons.length, 4);
    for (final r in StatusRules.rejectReasons) {
      expect(StatusRules.rejectReasonLabel(r), isNot(r));
    }
    expect(StatusRules.rejectReasonLabel('hors_competence'), 'Hors compétence');
  });
}
