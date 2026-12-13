/// Every failure the data layer can produce (R6). Sealed: a `switch` over it
/// does not compile until every subclass is handled — no `default`.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No route to the host or no answer in time (SocketException,
/// TimeoutException, http.ClientException).
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

/// 401 — the token is missing, wrong or expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Not signed in']);
}

/// 404 — the resource is gone.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// Any other 4xx: the server rejected what we sent.
final class RequestException extends ApiException {
  RequestException(this.statusCode) : super('Request rejected ($statusCode)');

  final int statusCode;
}

/// 5xx: the server failed.
final class ServerException extends ApiException {
  ServerException(this.statusCode) : super('Server error ($statusCode)');

  final int statusCode;
}

/// The body was not what we expected: broken JSON, a wrong type, or an
/// unexpected 2xx status. The message names the resource and the field.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
