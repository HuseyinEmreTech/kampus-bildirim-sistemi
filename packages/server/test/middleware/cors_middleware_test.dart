import 'package:campus_server/src/middleware/cors_middleware.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('config_empty_deniesCrossOrigin', () {
    expect(corsOriginsFromEnvironment({}), isEmpty);
    expect(corsOriginsFromEnvironment({'CORS_ORIGINS': ' '}), isEmpty);
  });
  test('config_exactOrigins_deduplicated', () {
    expect(
      corsOriginsFromEnvironment({
        'CORS_ORIGINS':
            'https://web.test, http://localhost:8000,https://web.test',
      }),
      {'https://web.test', 'http://localhost:8000'},
    );
  });
  test('config_invalidOrigins_rejected', () {
    for (final value in [
      '*',
      'null',
      'https://web.test/',
      'https://user@web.test',
      'https://web.test?a=1',
      'https://web.test#x',
      'file:///tmp/a',
      'https://web.test,',
    ]) {
      expect(
        corsOriginsFromEnvironment({'CORS_ORIGINS': value}),
        isNull,
        reason: value,
      );
    }
  });
  for (final method in ['GET', 'OPTIONS']) {
    test('cors_allowedOrigin_${method}_setsExactHeader', () async {
      var called = false;
      final app = const Pipeline()
          .addMiddleware(corsHeaders(allowedOrigins: {'https://web.test'}))
          .addHandler((_) {
            called = true;
            return Response.ok('ok', headers: {'vary': 'Accept-Encoding'});
          });
      final response = await app(
        Request(
          method,
          Uri.parse('https://api.test/'),
          headers: {'origin': 'https://web.test'},
        ),
      );
      expect(
        response.headers['access-control-allow-origin'],
        'https://web.test',
      );
      expect(response.headers['vary'], contains('Origin'));
      expect(called, method != 'OPTIONS');
      if (method == 'GET') {
        expect(response.headers['vary'], contains('Accept-Encoding'));
      }
    });
  }
  test('cors_prefixSpoof_noAllowHeader', () async {
    final app = const Pipeline()
        .addMiddleware(corsHeaders(allowedOrigins: {'https://web.test'}))
        .addHandler((_) => Response.ok('ok'));
    final response = await app(
      Request(
        'GET',
        Uri.parse('https://api.test/'),
        headers: {'origin': 'https://web.test.attacker.test'},
      ),
    );
    expect(response.headers['access-control-allow-origin'], isNull);
  });
  test('cors_noOrigin_keepsNormalResponse', () async {
    final app = const Pipeline()
        .addMiddleware(corsHeaders())
        .addHandler((_) => Response.ok('ok'));
    final response = await app(Request('GET', Uri.parse('https://api.test/')));
    expect(await response.readAsString(), 'ok');
    expect(response.headers['access-control-allow-origin'], isNull);
  });
  test('cors_preflight_returnsAllowHeaders', () async {
    final app = const Pipeline()
        .addMiddleware(corsHeaders(allowedOrigins: {'https://web.test'}))
        .addHandler((_) => fail('preflight uygulamaya ulaşmamalı'));
    final response = await app(
      Request(
        'OPTIONS',
        Uri.parse('https://api.test/'),
        headers: {'origin': 'https://web.test'},
      ),
    );
    expect(response.statusCode, 204);
    expect(
      response.headers['access-control-allow-headers'],
      allOf(contains('Authorization'), contains('Content-Type')),
    );
    expect(response.headers['access-control-allow-methods'], contains('PUT'));
  });
}
