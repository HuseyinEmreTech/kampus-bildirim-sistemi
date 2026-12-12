import 'dart:convert';

import 'package:campus_app/mobil/features/auth/data/auth_source.dart';
import 'package:campus_app/mobil/features/auth/data/http_auth_source.dart';
import 'package:campus_app/mobil/features/auth/data/session.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Gelen istekleri kaydeden ve verilen yanıtı döndüren sahte sunucu.
({HttpAuthSource source, List<http.Request> requests}) sourceWith(
  Future<http.Response> Function() respond,
) {
  final requests = <http.Request>[];
  final api = ApiClient(
    baseUrl: Uri.parse('http://sunucu.test'),
    token: () => null,
    client: MockClient((request) async {
      requests.add(request);
      return respond();
    }),
  );
  return (source: HttpAuthSource(api), requests: requests);
}

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response error(String code, int status) => json({
  'error': {'code': code, 'message': 'Hata'},
}, status);

/// `POST /api/auth/login` yanıtı (AuthResponse), sahte veri.
const authResponse = {
  'accessToken': 'sahte-erisim',
  'refreshToken': 'sahte-yenileme',
  'user': {
    'userId': '5c98741b-64c8-49de-9e68-3d7a2f44802b',
    'fullName': 'Ayşe Yılmaz',
    'role': 'Student',
  },
};

Future<LoginResult> login(HttpAuthSource source) =>
    source.login(email: 'ayse@ornek.edu', password: 'parola1');

void main() {
  test('login_postsCredentials_andReturnsSession', () async {
    final fake = sourceWith(() async => json(authResponse, 200));

    final result = await login(fake.source);

    final request = fake.requests.single;
    expect(request.method, 'POST');
    expect(request.url.path, '/api/auth/login');
    expect(jsonDecode(request.body), {
      'email': 'ayse@ornek.edu',
      'password': 'parola1',
    });
    final session = (result as LoginSucceeded).session;
    expect(session.accessToken, 'sahte-erisim');
    expect(session.role, UserRole.student);
  });

  test('login_rejected_whenCredentialsWrong', () async {
    final fake = sourceWith(() async => error('INVALID_CREDENTIALS', 401));

    expect(await login(fake.source), isA<LoginRejected>());
  });

  test('login_failed_whenRateLimitedOrServerError', () async {
    for (final status in [429, 500]) {
      final fake = sourceWith(() async => error('RATE_LIMITED', status));

      expect(await login(fake.source), isA<LoginFailed>(), reason: '$status');
    }
  });

  test('login_failed_whenUnreachableOrBodyUnexpected', () async {
    final offline = sourceWith(
      () async => throw http.ClientException('bağlantı yok'),
    );
    final odd = sourceWith(() async => json({'accessToken': 'x'}, 200));

    expect(await login(offline.source), isA<LoginFailed>());
    expect(await login(odd.source), isA<LoginFailed>());
  });
}
