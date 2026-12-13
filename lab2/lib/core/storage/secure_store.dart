/// Where the auth token lives. Only ApiClient and AuthModel know about it;
/// no repository and no screen ever sees the token (R9).
abstract interface class SecureStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
