import '../../../core/api/api_exception.dart';
import '../models/session.dart';
import 'auth_repository.dart';

/// Local sign-in allowed by the brief ("login (fake or real)", F3).
/// Used in both modes: MockAPI has no auth endpoint, so a real login server
/// would add nothing the defence can check.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.latency = Duration.zero});

  static const String demoEmail = 'student@example.com';
  static const String demoPassword = 'student123';

  final Duration latency;

  @override
  Future<Session> signIn(String email, String password) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (email.trim().toLowerCase() != demoEmail || password != demoPassword) {
      throw const UnauthorizedException('Wrong email or password');
    }
    return Session(
      email: demoEmail,
      token: 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
