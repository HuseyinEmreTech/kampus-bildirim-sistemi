import 'dart:convert';

import 'package:campus_app/mobil/features/auth/data/session.dart';
import 'package:campus_app/mobil/features/auth/data/session_store.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

AuthController controllerFor(SessionStore store, {http.Client? client}) =>
    AuthController(
      store,
      api: ApiClient(
        baseUrl: Uri.parse('http://server.test'),
        token: () => null,
        client: client ?? MockClient((_) async => http.Response('', 204)),
      ),
    );

/// Oturumu bellekte tutan sahte depo.
class FakeSessionStore implements SessionStore {
  FakeSessionStore([this.stored]);

  Session? stored;

  @override
  Future<Session?> read() async => stored;

  @override
  Future<void> write(Session session) async => stored = session;

  @override
  Future<void> clear() async => stored = null;
}

http.Response jsonResponse(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const session = Session(
  accessToken: 'sahte-erisim',
  refreshToken: 'sahte-yenileme',
  userId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
  fullName: 'Ayşe Yılmaz',
  role: UserRole.student,
);

void main() {
  test('restore_setsSession_whenSessionStored', () async {
    final controller = controllerFor(FakeSessionStore(session));

    await controller.restore();

    expect(controller.isLoggedIn, isTrue);
    expect(controller.session?.fullName, 'Ayşe Yılmaz');
  });

  test('restore_staysLoggedOut_whenNothingStored', () async {
    final controller = controllerFor(FakeSessionStore());

    await controller.restore();

    expect(controller.isLoggedIn, isFalse);
  });

  test('signIn_savesSessionAndNotifies', () async {
    final store = FakeSessionStore();
    final controller = controllerFor(store);
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.signIn(session);

    expect(store.stored, session);
    expect(controller.session, session);
    expect(notified, 1);
  });

  test('signOut_clearsStoreAndNotifies', () async {
    final store = FakeSessionStore(session);
    final controller = controllerFor(store);
    await controller.restore();
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.signOut();

    expect(store.stored, isNull);
    expect(controller.isLoggedIn, isFalse);
    expect(notified, 1);
  });

  test('signOut_revokesRefreshToken', () async {
    final requests = <http.Request>[];
    final controller = controllerFor(
      FakeSessionStore(session),
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('', 204);
      }),
    );
    await controller.restore();
    await controller.signOut();
    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, '/api/auth/logout');
    expect(jsonDecode(requests.single.body), {
      'refreshToken': session.refreshToken,
    });
    expect(controller.session, isNull);
  });

  test('signOut_networkFailure_stillClearsLocalSession', () async {
    final store = FakeSessionStore(session);
    final controller = controllerFor(
      store,
      client: MockClient((_) async {
        throw http.ClientException('offline');
      }),
    );
    await controller.restore();
    await controller.signOut();
    expect(store.stored, isNull);
    expect(controller.session, isNull);
  });

  test('signOut_withoutApi_clearsLocalSessionOnly', () async {
    // Demo modunda (#170 kabuğu) API istemcisi yok: çıkış yalnız yerel oturumu siler.
    final store = FakeSessionStore(session);
    final controller = AuthController(store);
    await controller.restore();
    await controller.signOut();
    expect(store.stored, isNull);
    expect(controller.isLoggedIn, isFalse);
  });

  test('refresh_savesNewSession_whenServerAccepts', () async {
    final requests = <http.Request>[];
    final store = FakeSessionStore(session);
    final controller = controllerFor(
      store,
      client: MockClient((request) async {
        requests.add(request);
        return jsonResponse({
          ...session.toJson(),
          'accessToken': 'yeni-erisim',
          'refreshToken': 'yeni-yenileme',
        }, 200);
      }),
    );
    await controller.restore();

    final ok = await controller.refresh();

    expect(ok, isTrue);
    expect(requests.single.url.path, '/api/auth/refresh');
    expect(jsonDecode(requests.single.body), {
      'refreshToken': session.refreshToken,
    });
    expect(controller.session?.accessToken, 'yeni-erisim');
    expect(store.stored?.refreshToken, 'yeni-yenileme');
  });

  test('refresh_returnsFalse_whenServerRejects', () async {
    final controller = controllerFor(
      FakeSessionStore(session),
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'code': 'UNAUTHORIZED', 'message': 'Geçersiz'},
          }),
          401,
        ),
      ),
    );
    await controller.restore();

    expect(await controller.refresh(), isFalse);
    expect(controller.session, session);
  });

  test('refresh_sendsOneRequest_whenCalledTogether', () async {
    // Yenileme belirteci tek kullanımlık: aynı anda gelen iki 401 tek istek
    // göndermeli, yoksa ikincisi eski belirteçle reddedilir.
    var calls = 0;
    final controller = controllerFor(
      FakeSessionStore(session),
      client: MockClient((_) async {
        calls++;
        return jsonResponse(session.toJson(), 200);
      }),
    );
    await controller.restore();

    final results = await Future.wait([
      controller.refresh(),
      controller.refresh(),
    ]);

    expect(results, [true, true]);
    expect(calls, 1);
  });

  test('refresh_returnsFalse_whenLoggedOutOrDemo', () async {
    expect(await controllerFor(FakeSessionStore()).refresh(), isFalse);
    expect(await AuthController(FakeSessionStore(session)).refresh(), isFalse);
  });
}
