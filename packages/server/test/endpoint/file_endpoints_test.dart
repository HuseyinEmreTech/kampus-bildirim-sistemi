import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart';
import 'package:campus_server/src/endpoint/file_endpoints.dart';
import 'package:campus_server/src/middleware/auth_middleware.dart';
import 'package:campus_server/src/service/token_service.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../support/fake_photos.dart';
import '../support/fake_report_repository.dart';
import '../support/test_values.dart';

// GET /files/<reportId>/<ad> (#166). Yetki Rule 01'e uyar: öğrenci yalnızca
// kendi bildiriminin fotoğrafını, görevli hepsini görür; yetkisiz istek de 404
// alır, dosyanın varlığı sızmaz.
const otherStudentId = 'a0000000-0000-4000-8000-000000000002';
const reportId = 'c0000000-0000-4000-8000-000000000201';
const unknownReportId = 'c0000000-0000-4000-8000-000000000999';

const _photoName = 'a0000000000000000000000000000201.jpg';
const _resolutionName = 'b0000000000000000000000000000201.png';
const _otherName = 'c0000000000000000000000000000201.jpg';
const _photoPath = '/files/$reportId/$_photoName';
const _resolutionPath = '/files/$reportId/$_resolutionName';

const _jpegBytes = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];
const _pngBytes = [0x89, 0x50, 0x4E, 0x47, 4, 5, 6];

final tokens = TokenService(testJwtConfig);
final staffToken = tokens.createAccessToken(staffId, 'Staff');
final studentToken = tokens.createAccessToken(studentId, 'Student');

late FakeReportRepository reports;
late FakePhotos photos;
late Handler app;

void main() {
  setUp(() {
    reports = FakeReportRepository()..stored = _resolvedReport(studentId);
    photos = FakePhotos()
      ..files[_photoPath] = _jpegBytes
      ..files[_resolutionPath] = _pngBytes
      ..files['/files/$reportId/$_otherName'] = _jpegBytes;
    app = const Pipeline()
        .addMiddleware(authMiddleware(tokens))
        .addHandler(
          FileEndpoints(
            getReport: GetReportUseCase(reports),
            photos: photos,
          ).router.call,
        );
  });

  test('file_returnsBytesAndContentType', () async {
    final res = await app(_get(_photoPath, staffToken));

    expect(res.statusCode, 200);
    expect(res.headers['content-type'], 'image/jpeg');
    expect(res.headers['cache-control'], 'private');
    expect(await res.read().expand((chunk) => chunk).toList(), _jpegBytes);
  });

  test('student_readsOwnPhotos', () async {
    final photo = await app(_get(_photoPath, studentToken));
    final resolution = await app(_get(_resolutionPath, studentToken));

    expect(photo.statusCode, 200);
    expect(photo.headers['content-type'], 'image/jpeg');
    expect(resolution.statusCode, 200);
    expect(resolution.headers['content-type'], 'image/png');
    expect(
      await resolution.read().expand((chunk) => chunk).toList(),
      _pngBytes,
    );
  });

  test('student_gets404_forOthersPhoto', () async {
    reports.stored = _resolvedReport(otherStudentId);

    final res = await app(_get(_photoPath, studentToken));

    expect(res.statusCode, 404);
  });

  test('staff_readsAnyPhoto', () async {
    reports.stored = _resolvedReport(otherStudentId);

    final res = await app(_get(_photoPath, staffToken));

    expect(res.statusCode, 200);
    expect(res.headers['content-type'], 'image/jpeg');
  });

  test('anonymous_returns401', () async {
    final res = await app(_get(_photoPath, null));

    expect(res.statusCode, 401);
  });

  test('missing_returns404', () async {
    photos.files.remove(_photoPath);

    final res = await app(_get(_photoPath, staffToken));

    expect(res.statusCode, 404);
  });

  test('unknownReport_returns404', () async {
    reports.stored = null;

    final res = await app(
      _get('/files/$unknownReportId/$_photoName', staffToken),
    );

    expect(res.statusCode, 404);
  });

  test('pathTraversal_returns404', () async {
    const attempts = [
      '/files/../../etc/passwd',
      '/files/%2e%2e%2f%2e%2e%2fetc%2fpasswd',
      '/files/$reportId/..%2f..%2fetc%2fpasswd',
      '/files/$reportId/%2e%2e%2f%2e%2e%2fetc%2fpasswd',
      '/files/$reportId/../$_photoName',
    ];

    for (final path in attempts) {
      final res = await app(_get(path, staffToken));
      expect(res.statusCode, 404, reason: path);
    }
  });

  test('urlNotBelongingToReport_returns404', () async {
    // Dosya diskte var ama bu bildirimin photoUrl / resolutionPhotoUrl'i değil.
    final res = await app(_get('/files/$reportId/$_otherName', staffToken));

    expect(res.statusCode, 404);
  });
}

Request _get(String path, String? token) => Request(
  'GET',
  Uri.parse('http://localhost$path'),
  headers: token == null ? null : {'authorization': 'Bearer $token'},
);

/// Çözülmüş bildirim: hem ilk fotoğrafı (jpeg) hem sonuç fotoğrafı (png) var.
Report _resolvedReport(String reporterId) => Report.restore(
  ReportSnapshot(
    id: _ok(ReportId.create(reportId)),
    reporterId: _ok(UserId.create(reporterId)),
    assigneeId: _ok(UserId.create(staffId)),
    category: Category.ariza,
    description: 'B blok lambası yanmıyor',
    photo: _ok(
      Photo.create(url: _photoPath, contentType: 'image/jpeg', sizeBytes: 7),
    ),
    location: _ok(
      Location.create(latitude: 36.5871, longitude: 36.1742, source: 'Gps'),
    ),
    status: ReportStatus.cozuldu,
    createdAt: DateTime.utc(2026, 10, 2, 9, 15),
    takenAt: DateTime.utc(2026, 10, 2, 10),
    resolvedAt: DateTime.utc(2026, 10, 2, 11),
    resolutionPhoto: _ok(
      Photo.create(
        url: _resolutionPath,
        contentType: 'image/png',
        sizeBytes: 7,
      ),
    ),
  ),
);

T _ok<T>(Result<T, DomainError> result) =>
    (result as Success<T, DomainError>).value;
