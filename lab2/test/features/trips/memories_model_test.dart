import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trips/features/trips/memories_model.dart';

void main() {
  late Directory dir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('memories_test');
  });

  tearDown(() => dir.delete(recursive: true));

  Future<String> photo(String name) async =>
      (await File('${dir.path}/$name.jpg').writeAsBytes([1, 2, 3])).path;

  test(
    'a memory photo survives a restart (a new model, the same prefs)',
    () async {
      final first = MemoriesModel(await SharedPreferences.getInstance());
      final path = await photo('a');
      await first.setPhoto('7', path);

      final afterRestart = MemoriesModel(await SharedPreferences.getInstance());
      expect(afterRestart.photoFor('7'), path);
      expect(afterRestart.photoFor('8'), isNull);
    },
  );

  test('replacing a photo deletes the old file', () async {
    final model = MemoriesModel(await SharedPreferences.getInstance());
    final old = await photo('old');
    final fresh = await photo('new');
    await model.setPhoto('7', old);
    await model.setPhoto('7', fresh);
    expect(File(old).existsSync(), isFalse);
    expect(model.photoFor('7'), fresh);
  });

  test('remove (also used when the trip is deleted) forgets it and deletes the file', () async {
    final model = MemoriesModel(await SharedPreferences.getInstance());
    final path = await photo('a');
    await model.setPhoto('7', path);
    await model.remove('7');
    expect(model.photoFor('7'), isNull);
    expect(File(path).existsSync(), isFalse);
  });
}
