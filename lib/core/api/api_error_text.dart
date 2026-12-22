import 'api_exception.dart';

/// One user-facing sentence per [ApiException] subclass (F10).
/// Exhaustive switch, no `default`: adding a subclass breaks the build
/// until it has a message here.
class ApiErrorText {
  const ApiErrorText._();

  static String of(ApiException error) => switch (error) {
    NoConnectionException() => 'You are offline. Check the connection.',
    UnauthorizedException() => 'Your session has expired. Please sign in.',
    NotFoundException() => 'This item is gone. Go back and refresh.',
    ClientException(statusCode: 0) =>
      'No server is configured for this data yet.',
    ClientException(:final statusCode) =>
      'The request was rejected ($statusCode).',
    ServerException(:final statusCode) =>
      'The server is having trouble ($statusCode). Try again.',
    BadResponseException() => 'Something went wrong. Please try again.',
  };
}
