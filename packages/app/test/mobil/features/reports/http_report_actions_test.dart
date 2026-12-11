import 'dart:convert';
import 'dart:typed_data';

import 'package:campus_app/mobil/features/reports/data/http_report_actions.dart';
import 'package:campus_app/mobil/features/reports/data/report_assigner.dart';
import 'package:campus_app/mobil/features/reports/data/report_resolver.dart';
import 'package:campus_app/mobil/shared/api/api_client.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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

http.Response error(int status, String code, String message) => json({
  'error': {'code': code, 'message': message},
}, status);

/// JPEG imzasıyla başlayan sahte fotoğraf baytları.
final photo = PickedPhoto(
  bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]),
  contentType: 'image/jpeg',
);

/// Çok parçalı gövdede [name] alanının değeri.
String? fieldOf(http.Request request, String name) {
  final text = latin1.decode(request.bodyBytes);
  final match = RegExp('name="$name"\r\n\r\n([^\r]*)\r\n').firstMatch(text);
  return match?.group(1);
}

void main() {
  test('assign_maps409ToAlreadyTaken', () async {
    final ok = apiWith(
      () => json({'reportId': 'r1', 'status': 'Ustlenildi'}, 200),
    );
    final taken = apiWith(() => error(409, 'CONFLICT', 'Üstlenilmiş.'));
    final down = apiWith(() => error(500, 'INTERNAL', 'Hata'));

    final assigned = await HttpReportAssigner(ok.api).assign('r1');
    final conflict = await HttpReportAssigner(taken.api).assign('r1');
    final failed = await HttpReportAssigner(down.api).assign('r1');

    expect(ok.requests.single.method, 'PUT');
    expect(ok.requests.single.url.path, '/api/reports/r1/assignment');
    expect(assigned, isA<ReportAssigned>());
    expect(conflict, isA<ReportAlreadyTaken>());
    expect(failed, isA<ReportAssignFailed>());
  });

  test('resolve_sendsPhotoAndNote', () async {
    final ok = apiWith(
      () => json({'reportId': 'r1', 'status': 'Cozuldu'}, 200),
    );
    final notMine = apiWith(
      () => error(403, 'FORBIDDEN', 'Bu bildirimi siz üstlenmediniz.'),
    );
    final down = apiWith(() => error(500, 'INTERNAL', 'Hata'));

    final resolved = await HttpReportResolver(ok.api)
        .resolve(reportId: 'r1', photo: photo, note: 'Masalar silindi.');
    final rejected = await HttpReportResolver(notMine.api)
        .resolve(reportId: 'r1', photo: photo);
    final failed = await HttpReportResolver(down.api)
        .resolve(reportId: 'r1', photo: photo);

    final request = ok.requests.single;
    expect(request.method, 'PUT');
    expect(request.url.path, '/api/reports/r1/resolution');
    expect(fieldOf(request, 'note'), 'Masalar silindi.');
    expect(
      latin1.decode(request.bodyBytes),
      contains('name="resolutionPhoto"'),
    );
    expect(
      latin1.decode(request.bodyBytes),
      contains(latin1.decode(photo.bytes)),
    );
    expect(fieldOf(notMine.requests.single, 'note'), isNull);
    expect(resolved, isA<ReportResolved>());
    expect(
      (rejected as ReportResolveRejected).message,
      'Bu bildirimi siz üstlenmediniz.',
    );
    expect(failed, isA<ReportResolveFailed>());
  });

  test('resolve_mapsInvalidTransition', () async {
    // Arrange: bildirim üstlenilmemiş (Rule 03).
    final notAssigned = apiWith(
      () => error(409, 'INVALID_TRANSITION', 'Bildirim üstlenilmemiş.'),
    );

    // Act
    final result = await HttpReportResolver(notAssigned.api)
        .resolve(reportId: 'r1', photo: photo);

    // Assert: sunucunun mesajı kullanıcıya gösterilir.
    expect(
      (result as ReportResolveRejected).message,
      'Bildirim üstlenilmemiş.',
    );
  });

  test('resolve_maps408ToRejected', () async {
    // Arrange: yükleme zamanında bitmezse sunucu 408 döner.
    final rejected = apiWith(
      () => error(408, 'REQUEST_TIMEOUT', 'İstek zamanında tamamlanmadı.'),
    );

    // Act
    final result = await HttpReportResolver(rejected.api)
        .resolve(reportId: 'r1', photo: photo);

    // Assert
    expect(
      (result as ReportResolveRejected).message,
      'İstek zamanında tamamlanmadı.',
    );
  });

  test('resolve_maps400ToRejected', () async {
    // Arrange: fotoğraf eksikse sunucu 400 döner (Rule 04).
    final rejected = apiWith(
      () => error(400, 'VALIDATION_ERROR', 'Sonuç fotoğrafı zorunlu.'),
    );

    // Act
    final result = await HttpReportResolver(rejected.api)
        .resolve(reportId: 'r1', photo: photo);

    // Assert
    expect(
      (result as ReportResolveRejected).message,
      'Sonuç fotoğrafı zorunlu.',
    );
  });

  test('resolve_maps413ToRejected', () async {
    // Arrange: fotoğraf büyükse sunucu 413 döner (Rule 07).
    final rejected = apiWith(
      () => error(413, 'PAYLOAD_TOO_LARGE', 'Fotoğraf en fazla 5 MB olabilir.'),
    );

    // Act
    final result = await HttpReportResolver(rejected.api)
        .resolve(reportId: 'r1', photo: photo);

    // Assert
    expect(
      (result as ReportResolveRejected).message,
      'Fotoğraf en fazla 5 MB olabilir.',
    );
  });
}
