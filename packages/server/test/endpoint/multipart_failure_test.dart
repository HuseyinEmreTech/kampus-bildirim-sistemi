import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_application/campus_application.dart';
import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:campus_server/src/endpoint/report_creation_endpoint.dart';
import 'package:campus_server/src/endpoint/report_resolution_endpoint.dart';
import 'package:campus_server/src/middleware/auth_middleware.dart';
import 'package:campus_server/src/service/token_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

import '../support/campus.dart';
import '../support/fake_buildings.dart';
import '../support/fake_photos.dart';
import '../support/fake_report_repository.dart';
import '../support/test_values.dart';

// Yarım ya da bozuk fotoğraf yüklemesi (#231): `MimeMultipartException` 500 değil
// 400 VALIDATION_ERROR döner, gövde zamanında gelmezse 408 döner ve yarım
// (`.part`) dosya diskte kalmaz. Gövde yarıda kesilirse `mime` paketi parçanın
// akışını hiç kapatmaz; bu yüzden kesik gövde de boşta kalma zaman aşımıyla (408)
// sonlanır.
const _boundary = 'XYZ';
const _jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
const _shortTimeout = Duration(milliseconds: 100);

final tokens = TokenService(testJwtConfig);
final studentToken = tokens.createAccessToken(studentId, 'Student');
final staffToken = tokens.createAccessToken(staffId, 'Staff');

late FakeReportRepository reports;
late FakePhotos fakePhotos;
late Directory photoDir;
late Handler creationApp;
late Handler creationWithDiskApp;
late Handler resolutionApp;
late String reportId;

void main() {
  setUp(() {
    reports = FakeReportRepository()
      ..stored = assignedReport(studentId, staffId);
    reportId = reports.stored!.id.value;
    fakePhotos = FakePhotos();
    photoDir = Directory.systemTemp.createTempSync('fotograf-yukleme-test');

    ReportCreationEndpoint creation(
      LocalFileStorage photos, {
      Duration? timeout,
    }) => timeout == null
        ? ReportCreationEndpoint(
            createReport: ReportCreateUseCase(
              reports,
              FixedClock(DateTime.utc(2026, 10, 24, 22)),
              exampleCampus,
            ),
            photos: photos,
            buildings: FakeBuildings(),
          )
        : ReportCreationEndpoint(
            createReport: ReportCreateUseCase(
              reports,
              FixedClock(DateTime.utc(2026, 10, 24, 22)),
              exampleCampus,
            ),
            photos: photos,
            buildings: FakeBuildings(),
            bodyTimeout: timeout,
          );

    Handler guarded(Router router) => const Pipeline()
        .addMiddleware(authMiddleware(tokens))
        .addHandler(router.call);

    creationApp = guarded(creation(fakePhotos).router);
    creationWithDiskApp = guarded(
      creation(LocalFileStorage(photoDir), timeout: _shortTimeout).router,
    );
    resolutionApp = guarded(
      ReportResolutionEndpoint(
        resolveReport: ReportResolveUseCase(reports),
        photos: fakePhotos,
      ).router,
    );
  });

  tearDown(() => photoDir.deleteSync(recursive: true));

  test('create_malformedMultipart_returns400', () async {
    final res = await creationApp(
      _request('POST', '/api/reports', studentToken, utf8.encode('garbage')),
    );

    expect(res.statusCode, 400);
    expect(res.headers['content-type'], contains('application/json'));
    expect(await _errorCode(res), 'VALIDATION_ERROR');
    expect(fakePhotos.saved, isEmpty);
  });

  test('resolve_malformedMultipart_returns400', () async {
    final res = await resolutionApp(
      _request(
        'PUT',
        '/api/reports/$reportId/resolution',
        staffToken,
        utf8.encode('garbage'),
      ),
    );

    expect(res.statusCode, 400);
    expect(res.headers['content-type'], contains('application/json'));
    expect(await _errorCode(res), 'VALIDATION_ERROR');
  });

  test('create_truncatedPhoto_deletesPartFile', () async {
    // Fotoğraf parçası başlar ama kapanış sınırı hiç gelmez.
    final truncated = [..._photoPartStart, ..._jpeg];

    final res = await Future.value(
      creationWithDiskApp(
        _request('POST', '/api/reports', studentToken, truncated),
      ),
    ).timeout(const Duration(seconds: 5));

    expect(res.statusCode, 408);
    expect(_partFiles(), isEmpty);
  });

  test('create_stalledBody_returns408', () async {
    // Gövde başlar ama bir daha hiçbir bayt gelmez ve akış kapanmaz.
    final stalled = StreamController<List<int>>()
      ..add([..._photoPartStart, ..._jpeg]);
    addTearDown(stalled.close);

    final res = await Future.value(
      creationWithDiskApp(
        Request(
          'POST',
          Uri.parse('http://localhost/api/reports'),
          body: stalled.stream,
          headers: _headers(studentToken),
        ),
      ),
    ).timeout(const Duration(seconds: 5));

    expect(res.statusCode, 408);
    expect(await _errorCode(res), 'REQUEST_TIMEOUT');
    expect(_partFiles(), isEmpty);
  });
}

final _photoPartStart = utf8.encode(
  '--$_boundary\r\n'
  'Content-Disposition: form-data; name="photo"; filename="dosya"\r\n'
  'Content-Type: image/jpeg\r\n\r\n',
);

Map<String, String> _headers(String token) => {
  'content-type': 'multipart/form-data; boundary=$_boundary',
  'authorization': 'Bearer $token',
};

Request _request(String method, String path, String token, List<int> body) =>
    Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body,
      headers: _headers(token),
    );

Future<String?> _errorCode(Response res) async {
  final body = jsonDecode(await res.readAsString()) as Map<String, Object?>;
  return (body['error']! as Map<String, Object?>)['code'] as String?;
}

List<FileSystemEntity> _partFiles() => photoDir
    .listSync(recursive: true)
    .where((entity) => entity.path.endsWith('.part'))
    .toList();
