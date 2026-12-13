// The auth gate (R28, R29): the first screen depends on the stored token.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trips/core/app_deps.dart';
import 'package:trips/core/storage/memory_secure_store.dart';
import 'package:trips/core/trips_app.dart';
import 'package:trips/features/settings/settings_model.dart';
import 'package:trips/features/trips/memories_model.dart';

Future<AppDeps> _deps(MemorySecureStore store) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return AppDeps.fakes(
    store: store,
    settings: SettingsModel(prefs),
    memories: MemoriesModel(prefs),
    delay: Duration.zero,
  );
}

void main() {
  testWidgets('no token → login; signing in stores it and opens the app', (
    tester,
  ) async {
    final store = MemorySecureStore();
    await tester.pumpWidget(
      TripsApp(deps: await _deps(store), signedIn: false),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'qamqor');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(await store.readToken(), 'fake-token-qamqor');
  });

  testWidgets('a stored token opens the app, not login', (tester) async {
    final store = MemorySecureStore('saved-token');
    await tester.pumpWidget(TripsApp(deps: await _deps(store), signedIn: true));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}
