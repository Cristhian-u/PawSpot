import 'package:firebase_auth/firebase_auth.dart';
import 'package:pawspot/features/auth/auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthUser?> get authStateChanges => _auth.authStateChanges().map(
    (user) => user == null ? null : AuthUser(id: user.uid, email: user.email),
  );

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error.code));
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException {
      throw const AuthFailure(
        'No se pudo cerrar la sesión. Inténtalo otra vez.',
      );
    }
  }

  String _messageFor(String code) => switch (code) {
    'email-already-in-use' => 'Ya existe una cuenta con este correo.',
    'invalid-email' => 'El correo electrónico no es válido.',
    'weak-password' => 'La contraseña es demasiado débil.',
    'user-disabled' => 'Esta cuenta está deshabilitada.',
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'Correo o contraseña incorrectos.',
    'network-request-failed' =>
      'Sin conexión. Revisa internet e inténtalo otra vez.',
    'too-many-requests' => 'Demasiados intentos. Espera unos minutos.',
    _ => 'No se pudo completar la operación. Inténtalo otra vez.',
  };
}
