import 'api_exception.dart';

/// One sentence per failure, shown on screens and in SnackBars (F10).
/// An exhaustive switch: add a subclass to ApiException and this stops
/// compiling until it has a message.
String apiErrorText(ApiException error) => switch (error) {
  NoConnectionException() => 'You are offline. Check the connection and retry.',
  UnauthorizedException() => 'Your session has expired. Sign in again.',
  NotFoundException() => 'This item is gone. Go back and refresh.',
  RequestException(:final statusCode) =>
    'The server rejected the request ($statusCode).',
  ServerException(:final statusCode) =>
    'The server failed ($statusCode). Try again in a moment.',
  BadResponseException() => 'The server sent something unexpected.',
};
