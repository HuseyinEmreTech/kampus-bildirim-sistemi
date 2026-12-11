import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

const _startupTimeout = Duration(seconds: 30);

/// Kampüs sınırı eksikse sunucu açılmaz (#164): sınırsız açılan sunucu
/// Rule 06'yı sessizce uygulamamış olurdu.
void main() {
  test('server_withoutCampusBounds_doesNotStart', () async {
    final files = await Directory.systemTemp.createTemp('campus-bounds-');
    addTearDown(() => files.delete(recursive: true));
    final environment = Map<String, String>.of(Platform.environment)
      ..removeWhere((key, _) => key.startsWith('CAMPUS_'))
      ..addAll({
        'DATABASE_URL': 'postgres://test:test@127.0.0.1:1/test?sslmode=disable',
        'FILES_DIR': files.path,
        'JWT_ACCESS_SECRET': 'test-access-secret-with-at-least-32-characters',
        'JWT_REFRESH_SECRET': 'test-refresh-secret-with-at-least-32-characters',
      });
    // sonar.yml testleri `flutter test` ile koşar; orada resolvedExecutable Dart
    // CLI değil flutter_tester'dır (login_limit_config_test ile aynı çözüm).
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final dartExecutable = flutterRoot == null
        ? Platform.resolvedExecutable
        : '$flutterRoot/bin/cache/dart-sdk/bin/'
              'dart${Platform.isWindows ? '.exe' : ''}';
    final server = await Process.start(dartExecutable, [
      'run',
      'bin/server.dart',
    ], environment: environment);
    addTearDown(server.kill);
    final output = server.stdout.transform(utf8.decoder).join();
    final errors = server.stderr.drain<void>();

    expect(await server.exitCode.timeout(_startupTimeout), isNot(0));
    expect(await output, contains('CAMPUS_SW_LAT'));
    await errors;
  });
}
