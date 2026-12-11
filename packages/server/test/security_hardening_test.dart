import 'dart:convert';
import 'dart:io';

import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:campus_server/src/endpoint/auth_endpoints.dart';
import 'package:campus_server/src/http/photo_responses.dart';
import 'package:campus_server/src/middleware/security_headers_middleware.dart';
import 'package:campus_server/src/service/auth_service.dart';
import 'package:campus_server/src/service/password_hasher.dart';
import 'package:campus_server/src/service/token_service.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../bin/server.dart' as server;
import 'support/fake_repositories.dart';
import 'support/test_values.dart';

// 4x2 PNG; düşük piksel sınırıyla büyük resim ayırmadan sınır davranışı ölçülür.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAQAAAACCAIAAADwyuo0AAAAEElEQVR4nGP4z8AARwzIHABvqgf5gNwAKAAAAABJRU5ErkJggg==';

void main() {
  test('verify_missingExp_returnsUnauthorized', () {
    final token = JWT(
      {'role': 'Student'},
      subject: studentId,
      issuer: 'campus-report',
    ).sign(SecretKey(testAccessSecret), algorithm: JWTAlgorithm.HS256);
    expect(TokenService(testJwtConfig).verifyAccessToken(token), isNull);
  });

  test('verifyRefresh_missingExp_returnsUnauthorized', () {
    final token = JWT(
      <String, Object?>{},
      subject: studentId,
      issuer: 'campus-report',
    ).sign(SecretKey(testRefreshSecret), algorithm: JWTAlgorithm.HS256);
    expect(TokenService(testJwtConfig).verifyRefreshToken(token), isNull);
  });

  test('securityHeaders_doNotExposeServer', () async {
    final app = const Pipeline()
        .addMiddleware(securityHeaders())
        .addHandler(
          (_) => Response.ok(
            'ok',
            headers: {
              'x-powered-by': 'Dart with package:shelf',
              'x-xss-protection': '1; mode=block',
            },
          ),
        );
    final response = await app(Request('GET', Uri.parse('http://local.test/')));
    expect(response.headers, isNot(contains('x-powered-by')));
    expect(response.headers['x-xss-protection'], anyOf(isNull, '0'));
  });

  test('save_overPixelLimit_returnsPixelMessage', () async {
    final root = await Directory.systemTemp.createTemp('pixel_response_');
    addTearDown(() => root.delete(recursive: true));
    final storage = LocalFileStorage(root, maxPixels: 1);
    final result = await storage.save(
      'c2320000-0000-4000-8000-000000000001',
      Stream.value(base64Decode(_png)),
      'image/png',
    );
    expect(result, isA<PhotoRejected>());
    final response = photoRejected((result as PhotoRejected).reason, 'photo');
    final json = jsonDecode(await response.readAsString()) as Map;
    expect((json['error'] as Map)['message'], contains('piksel'));
  });

  test('logout_revokesRefreshToken', () async {
    final hasher = PasswordHasher(cost: 4);
    final users = FakeUsers()
      ..users.add((
        userId: studentId,
        fullName: 'Test Öğrenci',
        email: 'test@ornek.edu',
        passwordHash: hasher.hash(testPassword),
        role: 'Student',
      ));
    final app = AuthEndpoints(
      AuthService(
        users: users,
        sessions: FakeSessions(),
        tokens: TokenService(testJwtConfig),
        hasher: hasher,
      ),
    ).router.call;
    Future<Response> post(String path, Map<String, Object?> body) => app(
      Request(
        'POST',
        Uri.parse('http://local.test/api/auth/$path'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    final login = await post('login', {
      'email': 'test@ornek.edu',
      'password': testPassword,
    });
    final token =
        (jsonDecode(await login.readAsString()) as Map)['refreshToken'];
    final logout = await post('logout', {'refreshToken': token});
    expect(logout.statusCode, 204);
    final refresh = await post('refresh', {'refreshToken': token});
    expect(refresh.statusCode, 401);
  });

  test('cors_unknownOrigin_noAllowHeader', () async {
    final app = const Pipeline()
        .addMiddleware(server.corsHeaders())
        .addHandler((_) => Response.ok('ok'));
    for (final method in ['GET', 'OPTIONS']) {
      final response = await app(
        Request(
          method,
          Uri.parse('http://local.test/'),
          headers: {'origin': 'https://unknown.test'},
        ),
      );
      expect(response.headers, isNot(contains('access-control-allow-origin')));
    }
  });

  test('logout_invalidBody_returnsValidationError', () async {
    final app = AuthEndpoints(
      AuthService(
        users: FakeUsers(),
        sessions: FakeSessions(),
        tokens: TokenService(testJwtConfig),
        hasher: PasswordHasher(cost: 4),
      ),
    ).router.call;
    for (final body in [
      null,
      <String, Object?>{},
      {'refreshToken': 123},
      {'refreshToken': ''},
    ]) {
      final response = await app(
        Request(
          'POST',
          Uri.parse('http://local.test/api/auth/logout'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode(body),
        ),
      );
      expect(response.statusCode, 400);
      final json = jsonDecode(await response.readAsString()) as Map;
      expect((json['error'] as Map)['code'], 'VALIDATION_ERROR');
    }
  });

  test('logout_unknownToken_idempotent', () async {
    final auth = AuthService(
      users: FakeUsers(),
      sessions: FakeSessions(),
      tokens: TokenService(testJwtConfig),
      hasher: PasswordHasher(cost: 4),
    );
    await auth.logout('unknown-test-token');
    await auth.logout('unknown-test-token');
  });
}
