import 'dart:convert';

import 'package:campus_app/mobil/features/reports/data/http_report_detail_source.dart';
import 'package:campus_app/mobil/features/reports/data/report_detail_source.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

({HttpReportDetailSource source, List<http.Request> requests}) sourceWith(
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
  return (source: HttpReportDetailSource(api), requests: requests);
}

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Sunucunun detay yanıtı (`reportDetailToJson`), sahte veri.
Map<String, Object?> detailJson({bool resolved = false}) => {
  'reportId': 'r1',
  'category': 'Ariza',
  'description': 'B blok 2. kat koridor lambası yanmıyor',
  'status': resolved ? 'Cozuldu' : 'Ustlenildi',
  'place': null,
  'buildingName': 'B Blok',
  'photoUrl': '/files/r1/lamba.jpg',
  'createdAt': '2026-10-15T09:15:00.000Z',
  'history': [
    {'status': 'Yeni', 'changedAt': '2026-10-15T09:15:00.000Z', 'note': null},
    {
      'status': 'Ustlenildi',
      'changedAt': '2026-10-16T08:00:00.000Z',
      'note': 'Yerine gidiliyor',
    },
  ],
  if (resolved) ...{
    'resolutionPhotoUrl': '/files/r1/sonuc.jpg',
    'resolutionNote': 'Lamba değiştirildi.',
  },
};

void main() {
  test('detail_parsesHistoryAndResolution', () async {
    final fake = sourceWith(() => json(detailJson(), 200));

    final result = await fake.source.fetch('r1');

    expect(fake.requests.single.url.path, '/api/reports/r1');
    final detail = (result as ReportDetailLoaded).detail;
    expect(detail.id, 'r1');
    expect(detail.category, ReportCategory.ariza);
    expect(detail.status, ReportStatus.ustlenildi);
    expect(detail.place, 'B Blok');
    expect(detail.createdAt, DateTime.utc(2026, 10, 15, 9, 15));
    expect(detail.history.map((change) => change.to), [
      ReportStatus.yeni,
      ReportStatus.ustlenildi,
    ]);
    expect(detail.history.last.note, 'Yerine gidiliyor');
    expect(detail.resolution, isNull);

    final solved = sourceWith(() => json(detailJson(resolved: true), 200));
    final closed =
        (await solved.source.fetch('r1') as ReportDetailLoaded).detail;
    expect(closed.status, ReportStatus.cozuldu);
    expect(closed.resolution?.note, 'Lamba değiştirildi.');
  });

  test('detail_resolutionWithoutNote_hasNullNote', () async {
    final body = detailJson(resolved: true)..['resolutionNote'] = null;
    final fake = sourceWith(() => json(body, 200));

    final detail = (await fake.source.fetch('r1') as ReportDetailLoaded).detail;

    expect(detail.resolution, isNotNull);
    expect(detail.resolution?.note, isNull);
  });

  test('fetch_photoUrlsAreFull_andCarryBearerHeader', () async {
    final fake = sourceWith(() => json(detailJson(resolved: true), 200));

    final detail = (await fake.source.fetch('r1') as ReportDetailLoaded).detail;

    expect(detail.photoUrl, 'http://sunucu.test/files/r1/lamba.jpg');
    expect(
      detail.resolution?.photoUrl,
      'http://sunucu.test/files/r1/sonuc.jpg',
    );
    expect(detail.resolution?.note, 'Lamba değiştirildi.');
    expect(detail.photoHeaders, {'Authorization': 'Bearer belirtec'});
  });

  test('detail_maps404ToNotFound', () async {
    final fake = sourceWith(
      () => json({
        'error': {'code': 'NOT_FOUND', 'message': 'Yok'},
      }, 404),
    );

    expect(await fake.source.fetch('r1'), isA<ReportDetailNotFound>());
  });

  test('fetch_failed_whenServerErrorsOrBodyUnexpected', () async {
    final failing = sourceWith(
      () => json({
        'error': {'code': 'INTERNAL', 'message': 'Hata'},
      }, 500),
    );
    final odd = sourceWith(() => json({'reportId': 'r1'}, 200));

    expect(await failing.source.fetch('r1'), isA<ReportDetailFailed>());
    expect(await odd.source.fetch('r1'), isA<ReportDetailFailed>());
  });
}
