// A sealed class and its subclasses must live in one library (file) —
// this is the one deliberate exception to "one class per file".

/// Every failure that can come out of the data layer.
/// Screens `switch` on it exhaustively, without `default` (R6).
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// SocketException, TimeoutException or http.ClientException — no network.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

/// HTTP 401 — the token is missing or expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// HTTP 404 — the resource is gone.
final class NotFoundException extends ApiException {
  const NotFoundException(super.message);
}

/// Any other 4xx.
final class ClientException extends ApiException {
  const ClientException(this.statusCode, super.message);

  final int statusCode;
}

/// Any 5xx.
final class ServerException extends ApiException {
  const ServerException(this.statusCode, super.message);

  final int statusCode;
}

/// The body is not JSON, or a field has the wrong type.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
