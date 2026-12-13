import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/features/trips/fake_trip_repository.dart';
import 'package:trips/features/trips/memories_model.dart';
import 'package:trips/features/trips/trips_model.dart';
import 'package:trips/features/trips/trips_screen.dart';

void main() {
  testWidgets('error state with Retry, then the trips', (tester) async {
    final repo = FakeTripRepository(
      delay: Duration.zero,
      failWith: const NoConnectionException(),
    );
    final model = TripsModel(repo);
    SharedPreferences.setMockInitialValues({});
    final memories = MemoriesModel(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider.value(value: memories),
        ],
        child: MaterialApp(home: TripsScreen(onBrowseCountries: () {})),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();

    expect(find.textContaining('offline'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
    expect(find.text('France'), findsOneWidget);
  });
}
