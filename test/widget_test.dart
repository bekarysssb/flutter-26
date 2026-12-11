import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:users/week14/core/api/api_client.dart';
import 'package:users/week14/core/api/api_exception.dart';
import 'package:users/week14/core/app_config.dart';
import 'package:users/week14/features/users/user.dart';
import 'package:users/week14/features/users/user_repository.dart';
import 'package:users/week14/features/users/users_model.dart';
import 'package:users/week14/main.dart';

class _EmptyRepo implements UserRepository {
  @override
  Future<List<User>> fetchUsers() async => const [];
}

void main() {
  group('User.fromJson', () {
    test('reads nested company and an id that arrives as 1.0', () {
      final u = User.fromJson({
        'id': 1.0,
        'name': 'A',
        'email': 'a@b.c',
        'company': {'name': 'Acme'},
      });
      expect(u.id, 1);
      expect(u.company, 'Acme');
    });
  });

  group('ApiClient', () {
    test('maps a 500 to HttpStatusException', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('oops', 500)),
        host: 'example.com',
      );
      expect(
        () => api.getJson('/users'),
        throwsA(
          isA<HttpStatusException>().having((e) => e.statusCode, 'code', 500),
        ),
      );
    });

    test('maps broken JSON to ParseException', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('not json', 200)),
        host: 'example.com',
      );
      expect(() => api.getJson('/users'), throwsA(isA<ParseException>()));
    });
  });

  group('UsersModel', () {
    test('data', () async {
      final m = UsersModel(FakeUserRepository(delay: Duration.zero));
      await m.load();
      expect(m.state, isA<UsersData>());
      expect((m.state as UsersData).users, hasLength(2));
    });

    test('error', () async {
      final m = UsersModel(
        FakeUserRepository(fail: true, delay: Duration.zero),
      );
      await m.load();
      expect(m.state, isA<UsersError>());
      expect((m.state as UsersError).error, isA<NetworkException>());
    });

    test('empty', () async {
      final m = UsersModel(_EmptyRepo());
      await m.load();
      expect(m.state, isA<UsersEmpty>());
    });
  });

  testWidgets('shows two fake users, then Retry after a failure', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeUserRepository(delay: Duration.zero, fail: true);

    await tester.pumpWidget(
      UsersApp(repo: repo, config: AppConfig.load(prefs, allowOverride: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text('You are offline'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
  });
}
