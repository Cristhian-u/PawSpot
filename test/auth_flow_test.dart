import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/app/pawspot_app.dart';
import 'package:pawspot/features/auth/auth_service.dart';

import 'support/test_preferences_repository.dart';

class TestAuthService implements AuthService {
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  int registrationCount = 0;
  int signInCount = 0;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    registrationCount++;
    _user = AuthUser(id: 'test-user', email: email);
    _changes.add(_user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCount++;
    _user = AuthUser(id: 'test-user', email: email);
    _changes.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

void main() {
  testWidgets('valida el registro y actualiza el perfil al salir', (
    tester,
  ) async {
    final auth = TestAuthService();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      PawSpotApp(
        authService: auth,
        preferencesRepository: TestPreferencesRepository(),
      ),
    );

    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo válido.'), findsOneWidget);
    expect(auth.registrationCount, 0);

    await tester.enterText(
      find.byKey(const Key('auth_email')),
      'ana@example.com',
    );
    await tester.enterText(find.byKey(const Key('auth_password')), 'clave123');
    await tester.enterText(
      find.byKey(const Key('auth_confirm_password')),
      'distinta',
    );
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
    expect(auth.registrationCount, 0);

    await tester.enterText(
      find.byKey(const Key('auth_confirm_password')),
      'clave123',
    );
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(auth.registrationCount, 1);
    expect(find.text('Sesión iniciada'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no hay una sesión activa'), findsOneWidget);

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth_email')),
      'ana@example.com',
    );
    await tester.enterText(find.byKey(const Key('auth_password')), 'clave123');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(auth.signInCount, 1);
    expect(find.text('Sesión iniciada'), findsOneWidget);
  });
}
