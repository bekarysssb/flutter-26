import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Accepts any username with the password `demo123`; anything else is a 401.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 300)});

  static const password = 'demo123';

  final Duration delay;

  @override
  Future<String> login(String username, String password) async {
    await Future<void>.delayed(delay);
    if (password != FakeAuthRepository.password) {
      throw const UnauthorizedException('Wrong username or password');
    }
    return 'fake-token-$username';
  }
}
