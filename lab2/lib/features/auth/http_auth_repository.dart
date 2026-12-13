import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/json/field_error.dart';
import '../../core/json/json_fields.dart';
import 'auth_repository.dart';

/// dummyjson.com POST /auth/login → {"accessToken": "...", ...}.
/// Test user: emilys / emilyspass. Wrong credentials answer 400.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> login(String username, String password) async {
    final json = await _api.post(
      '/auth/login',
      {'username': username, 'password': password, 'expiresInMins': 60},
      expect: const {200},
    );
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('login: expected an object');
    }
    try {
      return json.field<String>('accessToken');
    } on FieldError catch (e) {
      throw BadResponseException('login: $e');
    }
  }
}
