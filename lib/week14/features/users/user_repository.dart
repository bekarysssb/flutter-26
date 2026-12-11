import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

/// Screens and models depend on this interface only.
abstract interface class UserRepository {
  Future<List<User>> fetchUsers();
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<User>> fetchUsers() async {
    final json = await _api.getJson('/users');
    try {
      return (json as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError {
      throw const ParseException();
    }
  }
}

/// No network at all: used by --dart-define=USE_FAKES=true, by tests and
/// by the defence machine.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.fail = false,
    this.delay = const Duration(milliseconds: 300),
  });

  /// Flip to true to see the error state without touching the network.
  bool fail;
  final Duration delay;

  @override
  Future<List<User>> fetchUsers() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NetworkException();
    return const [
      User(
        id: 1,
        name: 'Leanne Graham',
        email: 'leanne@fake.dev',
        company: 'Romaguera-Crona',
      ),
      User(
        id: 2,
        name: 'Ervin Howell',
        email: 'ervin@fake.dev',
        company: 'Deckow-Crist',
      ),
    ];
  }
}
