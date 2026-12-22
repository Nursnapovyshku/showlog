import '../../../core/api/json_read.dart';

/// A signed-in user. Only [token] is secret; both are kept in secure storage.
class Session {
  const Session({required this.email, required this.token});

  final String email;
  final String token;

  /// "student@example.com" → "student" — shown on Settings.
  String get displayName => email.split('@').first;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    email: JsonRead.string(json, 'email'),
    token: JsonRead.string(json, 'token'),
  );

  Map<String, dynamic> toJson() => {'email': email, 'token': token};

  Session copyWith({String? email, String? token}) =>
      Session(email: email ?? this.email, token: token ?? this.token);
}
