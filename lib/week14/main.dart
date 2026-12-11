import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/app_config.dart';
import 'core/env.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final config = AppConfig.load(prefs, allowOverride: kDebugMode);

  // The commented line from Practice 13 is now a const switch.
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(ApiClient(http.Client(), host: config.host));

  runApp(UsersApp(repo: repo, config: config));
}

class UsersApp extends StatelessWidget {
  const UsersApp({super.key, required this.repo, required this.config});

  final UserRepository repo;
  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: MaterialApp(
        title: 'Users',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        ),
        home: const UsersScreen(),
      ),
    );
  }
}
