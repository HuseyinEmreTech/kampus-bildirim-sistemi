import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
  final server = await Process.start(Platform.resolvedExecutable, [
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
  test('loginLimit_readsFromEnv', () async {
    await _expectLoginLimit({'LOGIN_RATE_LIMIT_PER_MINUTE': '2'}, 2);
  });

  test('loginLimit_defaultsTo5', () async {
    await _expectLoginLimit({}, 5);
  });

  test('loginLimit_rejectsInvalidValue', () async {
    for (final value in ['', '0', '-1', '1.5', 'abc']) {
      final server = await _startServer({'LOGIN_RATE_LIMIT_PER_MINUTE': value});
      final output = server.stdout.transform(utf8.decoder).join();
      final errors = server.stderr.transform(utf8.decoder).join();
      expect(await server.exitCode.timeout(_startupTimeout), 1, reason: value);
      expect(
        '${await output}${await errors}',
        contains('LOGIN_RATE_LIMIT_PER_MINUTE'),
      );
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
