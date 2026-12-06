import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('databaseFixtures_useDistinctIdsAcrossTestFiles', () {
    final fixtureIds = RegExp(
      r"const \w+ = '([a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12})';",
    );
    final owners = <String, String>{};
    final files = Directory('test').listSync(recursive: true).whereType<File>();

    for (final file in files.where(
      (file) => file.path.endsWith('_test.dart'),
    )) {
      final source = file.readAsStringSync();
      if (!source.contains("@Tags(['db'])")) continue;
      for (final match in fixtureIds.allMatches(source)) {
        final id = match.group(1)!;
        expect(
          owners[id],
          isNull,
          reason: '$id hem ${owners[id]} hem ${file.path} içinde tanımlı.',
        );
        owners[id] = file.path;
      }
    }
    expect(owners, isNotEmpty);
  });
}
