// Tests de la feature auth : validateurs, modèle Profile, messages d'erreur,
// et redirection selon le rôle (avec un faux repository, sans Supabase).
import 'package:citycare/core/utils/validators.dart';
import 'package:citycare/features/auth/data/auth_repository.dart';
import 'package:citycare/features/auth/domain/auth_errors.dart';
import 'package:citycare/features/auth/domain/profile.dart';
import 'package:citycare/features/auth/presentation/auth_gate.dart';
import 'package:citycare/features/auth/presentation/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Faux repository : simule Supabase en mémoire.
class FakeAuthRepository extends AuthRepository {
  final Map<String, Profile> profiles;
  User? _user;

  FakeAuthRepository(this.profiles);

  @override
  User? get currentUser => _user;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'secret123') {
      throw const AuthException('Invalid login credentials',
          code: 'invalid_credentials');
    }
    _user = User(
      id: email,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '',
    );
  }

  @override
  Future<Profile?> fetchProfile(String userId) async => profiles[userId];

  @override
  Future<void> insertProfile(Profile profile) async {
    profiles[profile.id] = profile;
  }

  @override
  Future<void> signOut() async => _user = null;
}

Widget buildApp(AuthProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: const AuthGate(),
    ),
  );
}

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Email obligatoire');
      expect(Validators.email('abc'), 'Email invalide');
      expect(Validators.email('a@b.ma'), isNull);
    });
    test('mot de passe', () {
      expect(Validators.password('123'), '6 caractères minimum');
      expect(Validators.password('123456'), isNull);
    });
    test('téléphone marocain', () {
      expect(Validators.phone('0612345678'), isNull);
      expect(Validators.phone('06 12 34 56 78'), isNull);
      expect(Validators.phone('+212612345678'), isNull);
      expect(Validators.phone('12345'), isNotNull);
    });
  });

  test('Profile.fromMap / toMap', () {
    final p = Profile.fromMap(
        {'id': 'u1', 'full_name': 'Ali', 'phone': null, 'role': 'agent'});
    expect(p.fullName, 'Ali');
    expect(p.phone, '');
    expect(p.toMap()['role'], 'agent');
  });

  test('authErrorMessage traduit en français', () {
    expect(authErrorMessage('invalid_credentials', ''),
        'Email ou mot de passe incorrect.');
    expect(authErrorMessage(null, 'User already registered'),
        'Un compte existe déjà avec cet email.');
  });

  testWidgets('Sans session : écran de connexion et validation',
      (tester) async {
    final provider = AuthProvider(FakeAuthRepository({}));
    await provider.init();
    await tester.pumpWidget(buildApp(provider));

    expect(find.text('Se connecter'), findsOneWidget);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Email obligatoire'), findsOneWidget);
    expect(find.text('Mot de passe obligatoire'), findsOneWidget);
  });

  testWidgets('Mauvais mot de passe : SnackBar en français', (tester) async {
    final provider = AuthProvider(FakeAuthRepository({}));
    await provider.init();
    await tester.pumpWidget(buildApp(provider));

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'mauvais');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
  });

  testWidgets('Connexion admin → accueil admin, puis déconnexion',
      (tester) async {
    final repo = FakeAuthRepository({
      'admin@b.ma': const Profile(
          id: 'admin@b.ma', fullName: 'Admin', phone: '', role: 'admin'),
    });
    final provider = AuthProvider(repo);
    await provider.init();
    await tester.pumpWidget(buildApp(provider));

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@b.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Admin · Boîte de réception'), findsOneWidget);

    await tester.tap(find.byTooltip('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);
  });

  test('Profil manquant : recréé avec le rôle citoyen', () async {
    final repo = FakeAuthRepository({});
    final provider = AuthProvider(repo);
    final error = await provider.signIn('new@b.ma', 'secret123');
    expect(error, isNull);
    expect(provider.profile!.role, Profile.citoyen);
    expect(repo.profiles.containsKey('new@b.ma'), isTrue);
  });
}
