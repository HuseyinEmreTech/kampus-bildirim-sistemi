import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart' show Failure, Success;
import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../exception/exception_mapper.dart';
import '../middleware/auth_middleware.dart';

/// Fotoğraf sunumu: `GET /files/<reportId>/<ad>` (#166). Giriş gerekir.
///
/// Yetki Rule 01'dir ve [GetReportUseCase]'te: öğrenci yalnızca kendi
/// bildiriminin fotoğrafını, görevli hepsini görür. Burada ayrıca adres,
/// o bildirimin `photoUrl` ya da `resolutionPhotoUrl` değeri olmalıdır; olmayan,
/// yetkisiz ve başka bildirime ait her istek aynı 404'ü alır, böylece bir
/// dosyanın var olup olmadığı sızmaz. Dosya belleğe alınmadan akıtılır.
class FileEndpoints {
  FileEndpoints({required this._getReport, required this._photos});

  final GetReportUseCase _getReport;
  final LocalFileStorage _photos;

  /// Depo yalnızca bu uzantılarla kaydeder; tür uzantıdan bulunur.
  static const _contentTypes = {'jpg': 'image/jpeg', 'png': 'image/png'};

  Router get router => Router()..get('/files/<id>/<name>', _read);

  Future<Response> _read(Request request) async {
    final reportId = request.params['id']!;
    final url = '/files/$reportId/${request.params['name']}';
    final user = currentUser(request);

    final result = await _getReport.execute(
      reportId: reportId,
      currentUserId: user.userId,
      role: user.role,
    );
    final report = switch (result) {
      Success(:final value) => value.report,
      Failure() => null,
    };
    if (report == null) return _notFound();

    final isReportPhoto =
        url == report.photo.url || url == report.resolutionPhoto?.url;
    final contentType = _contentTypes[url.split('.').last];
    if (!isReportPhoto || contentType == null) return _notFound();

    final bytes = await _photos.openRead(url);
    if (bytes == null) return _notFound();
    return Response.ok(
      bytes,
      headers: {'content-type': contentType, 'cache-control': 'private'},
    );
  }

  static Response _notFound() => appErrorResponse(const NotFoundError());
}
