import '../models/session.dart';

/// Sign-in behind an interface, so a real auth server could replace the
/// fake one in main.dart without touching screens.
abstract interface class AuthRepository {
  /// Throws UnauthorizedException for wrong credentials.
  Future<Session> signIn(String email, String password);
}
