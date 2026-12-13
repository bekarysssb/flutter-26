/// Sign-in. Returns the access token; storing it is AuthModel's job.
abstract interface class AuthRepository {
  Future<String> login(String username, String password);
}
