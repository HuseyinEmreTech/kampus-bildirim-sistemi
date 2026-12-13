import 'dart:convert';

import 'package:campus_app/mobil/app/missing_server_app.dart';
import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/features/auth/data/session.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/reports_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';

/// `API_URL` verilmeyince kurulum yok, verilince bu adresteki sunucu (#174).
const serverUrl = 'http://sunucu.test';

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> authResponse(String accessToken) => {
  'accessToken': accessToken,
  'refreshToken': 'yenileme-$accessToken',
  'user': {
    'userId': '5c98741b-64c8-49de-9e68-3d7a2f44802b',
    'fullName': 'Ayşe Yılmaz',
    'role': 'Student',
  },
};

final emptyPage = {'items': <Object>[], 'page': 1, 'pageSize': 20, 'total': 0};

final unauthorized = json({
  'error': {'code': 'UNAUTHORIZED', 'message': 'Süresi doldu'},
}, 401);

const storedSession = Session(
  accessToken: 'eski',
  refreshToken: 'yenileme-eski',
  userId: '5c98741b-64c8-49de-9e68-3d7a2f44802b',
  fullName: 'Ayşe Yılmaz',
  role: UserRole.student,
);

MobilSetup? setupWith(
  String apiUrl, {
  http.Client? client,
  MemorySessionStore? store,
}) {
  final demo = FakeBackend();
  return mobilSetup(
    apiUrl: apiUrl,
    store: store ?? MemorySessionStore(),
    photoPicker: demo.photoPicker,
    gps: demo.gps,
    client: client,
  );
}

Future<void> loginAsStudent(WidgetTester tester, MobilSetup setup) async {
  await tester.pumpWidget(MobilApp(auth: setup.auth, sources: setup.sources));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'E-posta'),
    'ayse@ornek.edu',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('missingServerApp_saysWhatIsMissing', (tester) async {
    await tester.pumpWidget(const MissingServerApp());

    expect(find.text('Sunucu adresi verilmedi'), findsOneWidget);
  });

  test('mobilSetup_withoutApiUrl_returnsNull', () {
    expect(setupWith(''), isNull);
  });

  testWidgets('usesServer_whenApiUrlGiven', (tester) async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return switch (request.url.path) {
        '/api/auth/login' => json(authResponse('erisim'), 200),
        _ => json(emptyPage, 200),
      };
    });

    await loginAsStudent(tester, setupWith(serverUrl, client: client)!);

    expect(find.byType(ReportsListScreen), findsOneWidget);
    expect(requests.first.url.toString(), '$serverUrl/api/auth/login');
    final reports = requests.firstWhere(
      (request) => request.url.path == '/api/me/reports',
    );
    expect(reports.headers['Authorization'], 'Bearer erisim');
  });

  test('server_refreshesExpiredToken_andRetries', () async {
    final store = MemorySessionStore();
    await store.write(storedSession);
    final client = MockClient(
      (request) async =>
          switch ((request.url.path, request.headers['Authorization'])) {
            ('/api/auth/refresh', _) => json(authResponse('yeni'), 200),
            (_, 'Bearer yeni') => json(emptyPage, 200),
            _ => unauthorized,
          },
    );
    final setup = setupWith(serverUrl, client: client, store: store)!;
    await setup.auth.restore();

    final result = await setup.sources.myReports.fetchPage(
      offset: 0,
      limit: 20,
    );

    expect(result, isA<ReportsPageLoaded>());
    expect(setup.auth.session?.accessToken, 'yeni');
    expect((await store.read())?.accessToken, 'yeni');
  });

  test('server_signsOut_whenRefreshRejected', () async {
    final store = MemorySessionStore();
    await store.write(storedSession);
    final client = MockClient(
      (request) async => request.url.path == '/api/auth/logout'
          ? http.Response('', 204)
          : unauthorized,
    );
    final setup = setupWith(serverUrl, client: client, store: store)!;
    await setup.auth.restore();

    await setup.sources.myReports.fetchPage(offset: 0, limit: 20);
    await pumpEventQueue();

    expect(setup.auth.isLoggedIn, isFalse);
    expect(await store.read(), isNull);
  });
}
