/// Every failure the network layer can produce. Screens switch on these,
/// never on http or dart:io types.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// No route to the host: airplane mode, no INTERNET permission, wrong host.
final class NetworkException extends ApiException {
  const NetworkException([super.message = 'No connection to the server']);
}

/// The server did not answer within ApiClient.timeout.
final class TimeoutApiException extends ApiException {
  const TimeoutApiException([super.message = 'The server took too long']);
}

/// The server answered with a non-2xx status.
final class HttpStatusException extends ApiException {
  HttpStatusException(this.statusCode) : super('Server error $statusCode');

  final int statusCode;
}

/// The body was not the JSON we expected.
final class ParseException extends ApiException {
  const ParseException([super.message = 'Unexpected response from the server']);
}
