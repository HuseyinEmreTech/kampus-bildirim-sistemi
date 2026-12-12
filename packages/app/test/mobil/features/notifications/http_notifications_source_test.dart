import 'dart:convert';

import 'package:campus_app/mobil/features/notifications/data/http_notifications_source.dart';
import 'package:campus_app/mobil/features/notifications/data/notifications_source.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

({HttpNotificationsSource source, List<http.Request> requests}) sourceWith(
  http.Response Function() respond,
) {
  final requests = <http.Request>[];
  final api = ApiClient(
    baseUrl: Uri.parse('http://sunucu.test'),
    token: () => 'belirtec',
    client: MockClient((request) async {
      requests.add(request);
      return respond();
    }),
  );
  return (source: HttpNotificationsSource(api), requests: requests);
}

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Sunucunun bildirim sayfası (NotificationPage), sahte veri.
final notificationPage = {
  'unreadCount': 1,
  'items': [
    {
      'notificationId': 'n1',
      'reportId': 'r1',
      'type': 'ReportResolved',
      'message': 'Bildiriminiz çözüldü: koridor lambası',
      'createdAt': '2026-10-16T09:30:00.000Z',
      'readAt': null,
    },
    {
      'notificationId': 'n2',
      'reportId': 'r2',
      'type': 'ReportResolved',
      'message': 'Bildiriminiz çözüldü: musluk',
      'createdAt': '2026-10-15T08:00:00.000Z',
      'readAt': '2026-10-15T10:00:00.000Z',
    },
  ],
  'page': 1,
  'pageSize': 20,
};

void main() {
  test('fetchFirstPage_requestsFirstPage_andReadsItems', () async {
    final fake = sourceWith(() => json(notificationPage, 200));

    final result = await fake.source.fetchFirstPage();

    final request = fake.requests.single;
    expect(request.method, 'GET');
    expect(request.url.path, '/api/me/notifications');
    expect(request.url.queryParameters['page'], '1');
    final loaded = result as NotificationsLoaded;
    expect(loaded.unreadCount, 1);
    expect(loaded.items.map((item) => item.id), ['n1', 'n2']);
    expect(loaded.items.first.reportId, 'r1');
    expect(loaded.items.first.message, 'Bildiriminiz çözüldü: koridor lambası');
    expect(loaded.items.first.createdAt, DateTime.utc(2026, 10, 16, 9, 30));
    expect(loaded.items.map((item) => item.isRead), [false, true]);
  });

  test('fetchFirstPage_failed_whenServerErrorsOrBodyUnexpected', () async {
    final failing = sourceWith(
      () => json({
        'error': {'code': 'FORBIDDEN', 'message': 'Yasak'},
      }, 403),
    );
    final odd = sourceWith(
      () => json({
        'unreadCount': 0,
        'items': [
          {'notificationId': 'n1'},
        ],
      }, 200),
    );

    expect(await failing.source.fetchFirstPage(), isA<NotificationsFailed>());
    expect(await odd.source.fetchFirstPage(), isA<NotificationsFailed>());
  });

  test('markRead_putsReadPath_andReturnsTrue', () async {
    final fake = sourceWith(
      () => json({'notificationId': 'n1', 'read': true}, 200),
    );

    final marked = await fake.source.markRead('n1');

    expect(fake.requests.single.method, 'PUT');
    expect(fake.requests.single.url.path, '/api/me/notifications/n1/read');
    expect(marked, isTrue);
  });

  test('markRead_returnsFalse_whenNotFound', () async {
    final fake = sourceWith(
      () => json({
        'error': {'code': 'NOT_FOUND', 'message': 'Yok'},
      }, 404),
    );

    expect(await fake.source.markRead('n1'), isFalse);
  });
}
