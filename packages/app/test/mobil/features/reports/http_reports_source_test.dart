import 'dart:convert';

import 'package:campus_app/mobil/features/reports/data/http_reports_source.dart';
import 'package:campus_app/mobil/features/reports/data/report_json.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/data/staff_reports_source.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Gelen istekleri kaydeden ve verilen yanıtı döndüren sahte sunucu.
({ApiClient api, List<http.Request> requests}) apiWith(
  http.Response Function() respond,
) {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    return respond();
  });
  final api = ApiClient(
    baseUrl: Uri.parse('http://sunucu.test'),
    token: () => 'belirtec',
    client: client,
  );
  return (api: api, requests: requests);
}

http.Response json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Sunucunun liste yanıtı (`reportPageToJson`), sahte veri.
Map<String, Object?> page(List<Map<String, Object?>> items) => {
  'items': items,
  'page': 1,
  'pageSize': 20,
  'total': items.length,
};

Map<String, Object?> summary({
  String place = 'B Blok 2. kat',
  String? buildingName,
  String? photoUrl = '/files/r1/foto.jpg',
}) => {
  'reportId': 'r1',
  'category': 'Ariza',
  'description': 'Koridor lambası yanmıyor',
  'status': 'Ustlenildi',
  'place': place,
  'buildingName': buildingName,
  'photoUrl': photoUrl,
  'assigneeId': 'g1',
  'createdAt': '2026-10-15T09:15:00.000Z',
};

void main() {
  test('list_parsesPage', () async {
    final (:api, :requests) = apiWith(() => json(page([summary()]), 200));

    final result = await HttpReportsSource(api)
        .fetchPage(offset: 20, limit: 20);

    final item = (result as ReportsPageLoaded).items.single;
    expect(requests.single.url.path, '/api/me/reports');
    expect(requests.single.url.queryParameters, {
      'page': '2',
      'pageSize': '20',
    });
    expect(item.id, 'r1');
    expect(item.category, ReportCategory.ariza);
    expect(item.status, ReportStatus.ustlenildi);
    expect(item.place, 'B Blok 2. kat');
    expect(item.description, 'Koridor lambası yanmıyor');
    expect(item.imageUrl, 'http://sunucu.test/files/r1/foto.jpg');
    expect(
      item.createdAt.isAtSameMomentAs(DateTime.utc(2026, 10, 15, 9, 15)),
      isTrue,
    );
  });

  test('fetchPage_usesBuildingName_whenPlaceEmpty', () async {
    final (:api, requests: _) = apiWith(
      () => json(
        page([summary(place: '', buildingName: 'Kütüphane', photoUrl: null)]),
        200,
      ),
    );

    final result = await HttpReportsSource(api).fetchPage(offset: 0, limit: 20);

    final item = (result as ReportsPageLoaded).items.single;
    expect(item.place, 'Kütüphane');
    expect(item.imageUrl, isNull);
  });

  test('fromJson_utcCreatedAt_returnsLocalTime', () {
    // Arrange: sunucu UTC ("Z") gönderir; kart tarihi yerel saate göre yazar.
    final json = summary();

    // Act
    final item = reportListItemFromJson(json, photoUrlOf: (path) => path);

    // Assert
    expect(item!.createdAt.isUtc, isFalse);
    expect(
      item.createdAt,
      DateTime.parse('2026-10-15T09:15:00.000Z').toLocal(),
    );
  });

  test('fromJson_nullPlace_usesBuildingName', () {
    // Arrange: yer tarifi isteğe bağlı; sunucu alanı null gönderebilir (#254).
    final json = {...summary(buildingName: 'Kütüphane'), 'place': null};

    // Act
    final item = reportListItemFromJson(json, photoUrlOf: (path) => path);

    // Assert
    expect(item?.place, 'Kütüphane');
  });

  test('fromJson_nonStringDescription_returnsNull', () {
    // Arrange: açıklama metin değil (sunucu hatası ya da bozuk yanıt).
    final json = {...summary(), 'description': 42};

    // Act
    final item = reportListItemFromJson(json, photoUrlOf: (path) => path);

    // Assert: bildirim yine okunur, yalnızca açıklama boş kalır.
    expect(item, isNotNull);
    expect(item!.description, isNull);
  });

  test('fetchPage_fails_onErrorOrUnexpectedBody', () async {
    for (final response in [
      json({
        'error': {'code': 'FORBIDDEN', 'message': 'Yetki yok'},
      }, 403),
      json({'items': 'bozuk'}, 200),
      json(
        page([
          {...summary(), 'category': 'Bilinmeyen'},
        ]),
        200,
      ),
    ]) {
      final (:api, requests: _) = apiWith(() => response);

      final result = await HttpReportsSource(api)
          .fetchPage(offset: 0, limit: 20);

      expect(result, isA<ReportsPageFailed>(), reason: response.body);
    }
  });

  test('staffFetchPage_sendsViewAndCategory', () async {
    final (:api, :requests) = apiWith(() => json(page([]), 200));
    final source = HttpStaffReportsSource(api);

    await source.fetchPage(
      StaffReportsView.incoming,
      category: ReportCategory.temizlik,
      offset: 0,
      limit: 20,
    );
    await source.fetchPage(StaffReportsView.mine, offset: 0, limit: 20);

    expect(requests.first.url.path, '/api/reports');
    expect(requests.first.url.queryParameters, {
      'page': '1',
      'pageSize': '20',
      'status': 'Yeni',
      'category': 'Temizlik',
    });
    expect(requests.last.url.queryParameters, {
      'page': '1',
      'pageSize': '20',
      'assignee': 'me',
    });
  });

  test('fetchPage_addsAuthorizationHeaderToPhotos', () async {
    // Arrange
    final fake = apiWith(() => json(page([summary()]), 200));

    // Act
    final result = await HttpReportsSource(fake.api)
        .fetchPage(offset: 0, limit: 20);

    // Assert: küçük resim `/files/...` Bearer istediğinden başlık da gelir.
    final items = (result as ReportsPageLoaded).items;
    expect(items.single.imageHeaders, {'Authorization': 'Bearer belirtec'});
  });
}
