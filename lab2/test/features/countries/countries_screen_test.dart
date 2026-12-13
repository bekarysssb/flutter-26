import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/features/countries/countries_model.dart';
import 'package:trips/features/countries/countries_screen.dart';
import 'package:trips/features/countries/fake_country_repository.dart';

void main() {
  testWidgets('ServerException(503): the status on screen, then Retry loads', (
    tester,
  ) async {
    // A phone-sized screen, so the list (not the grid) is drawn.
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final repo = FakeCountryRepository(
      delay: Duration.zero,
      failWith: ServerException(503),
    );
    final model = CountriesModel(repo, debounce: Duration.zero);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: CountriesScreen()),
      ),
    );
    unawaited(model.load());
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Australia'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
