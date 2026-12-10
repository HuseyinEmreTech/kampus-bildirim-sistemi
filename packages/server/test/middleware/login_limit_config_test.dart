import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_server/src/middleware/rate_limit_middleware.dart';
import 'package:test/test.dart';

const _startupTimeout = Duration(seconds: 15);
const _loginUrl = 'http://127.0.0.1:8080/api/auth/login';

Future<Process> _startServer(Map<String, String> config) async {
  final files = await Directory.systemTemp.createTemp('campus-login-limit-');
  addTearDown(() => files.delete(recursive: true));
  final environment = Map<String, String>.of(Platform.environment)
    ..remove('LOGIN_RATE_LIMIT_PER_MINUTE')
    ..addAll({
      'DATABASE_URL': 'postgres://test:test@127.0.0.1:1/test?sslmode=disable',
      'FILES_DIR': files.path,
      'JWT_ACCESS_SECRET': 'test-access-secret-with-at-least-32-characters',
      'JWT_REFRESH_SECRET': 'test-refresh-secret-with-at-least-32-characters',
      ...config,
    });
  // flutter test altında resolvedExecutable, Dart CLI yerine flutter_tester'dır.
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final dartExecutable = flutterRoot == null
      ? Platform.resolvedExecutable
      : '$flutterRoot/bin/cache/dart-sdk/bin/'
            'dart${Platform.isWindows ? '.exe' : ''}';
  final server = await Process.start(dartExecutable, [
    'run',
    'bin/server.dart',
  ], environment: environment);
  addTearDown(() async {
    server.kill();
    await server.exitCode.timeout(_startupTimeout);
  });
  return server;
}

Future<void> _expectLoginLimit(Map<String, String> config, int limit) async {
  final server = await _startServer(config);
  final ready = Completer<void>();
  final output = server.stdout.transform(utf8.decoder).listen((line) {
    if (line.contains('Server listening on port') && !ready.isCompleted) {
      ready.complete();
    }
  });
  final errors = server.stderr.listen((_) {});
  addTearDown(output.cancel);
  addTearDown(errors.cancel);
  await ready.future.timeout(_startupTimeout);

  final client = HttpClient();
  addTearDown(() => client.close(force: true));
  for (var attempt = 0; attempt <= limit; attempt++) {
    final request = await client.postUrl(Uri.parse(_loginUrl));
    request.headers.contentType = ContentType.json;
    request.write('{}');
    final response = await request.close();
    final body = jsonDecode(await response.transform(utf8.decoder).join());
    expect(response.statusCode, attempt < limit ? 400 : 429);
    expect(
      body['error']['code'],
      attempt < limit ? 'VALIDATION_ERROR' : 'RATE_LIMITED',
    );
  }
}

void main() {
  test('loginLimit_worksWithDefaultPortOccupied', () async {
    try {
      final occupied = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        8080,
      );
      addTearDown(occupied.close);
    } on SocketException catch (error) {
      // Başka bir süreç zaten dinliyorsa onu kapatmadan aynı koşulu sınarız.
      expect(error.osError?.errorCode, isIn([48, 98, 10048]));
    }
    await _expectLoginLimit({'LOGIN_RATE_LIMIT_PER_MINUTE': '2'}, 2);
  });

  test('loginLimit_readsFromEnv', () async {
    await _expectLoginLimit({'LOGIN_RATE_LIMIT_PER_MINUTE': '2'}, 2);
  });

  test('loginLimit_defaultsTo5', () async {
    await _expectLoginLimit({}, 5);
  });

  test('loginLimit_rejectsInvalidValue', () {
    for (final value in ['', '0', '-1', '1.5', 'abc']) {
      expect(
        RateLimitRule.loginFromEnvironment({
          'LOGIN_RATE_LIMIT_PER_MINUTE': value,
        }),
        isNull,
        reason: 'Geçersiz değer: $value',
      );
    }
  });
}
