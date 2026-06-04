import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }

  User? get currentUser {
    return _auth.currentUser;
  }

  bool get isLoggedIn {
    return _auth.currentUser != null;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || password.trim().isEmpty) {
      throw FirebaseAuthException(
        code: 'empty-fields',
        message: 'Debes ingresar correo y contraseña.',
      );
    }

    return _auth.signInWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String getErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'empty-fields':
        return 'Debes ingresar correo y contraseña.';
      case 'invalid-email':
        return 'El correo electrónico no tiene un formato válido.';
      case 'user-disabled':
        return 'Esta cuenta fue deshabilitada.';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo.';
      case 'wrong-password':
        return 'La contraseña es incorrecta.';
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta nuevamente más tarde.';
      case 'network-request-failed':
        return 'No hay conexión a internet.';
      default:
        return error.message ?? 'No se pudo iniciar sesión.';
    }
  }
}