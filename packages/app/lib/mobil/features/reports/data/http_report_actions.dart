import '../../../shared/api/api_client.dart';
import '../../../shared/api/multipart.dart';
import '../../../shared/photo/photo_picker.dart';
import 'http_report_creator.dart';
import 'report_assigner.dart';
import 'report_resolver.dart';

/// Başka görevli daha önce üstlendiyse sunucunun durum kodu (Rule 02).
const _conflict = 409;

/// Üstlenme: `PUT /api/reports/{id}/assignment` (Çağdaş #117). 409 başka
/// görevli aldı demektir.
class HttpReportAssigner implements ReportAssigner {
  HttpReportAssigner(this._api);

  final ApiClient _api;

  @override
  Future<ReportAssignResult> assign(String reportId) async {
    final response = await _api.put('/api/reports/$reportId/assignment');
    return switch (response) {
      ApiSuccess() => const ReportAssigned(),
      ApiError(status: _conflict) => const ReportAlreadyTaken(),
      ApiError() || ApiUnreachable() => const ReportAssignFailed(),
    };
  }
}

/// Çözme: `PUT /api/reports/{id}/resolution`, `multipart/form-data`
/// (Çağdaş #119): `resolutionPhoto` (zorunlu) ve isteğe bağlı `note`.
class HttpReportResolver implements ReportResolver {
  HttpReportResolver(this._api);

  final ApiClient _api;

  @override
  Future<ReportResolveResult> resolve({
    required String reportId,
    required PickedPhoto photo,
    String? note,
  }) async {
    final response = await _api.send(
      multipartRequest(
        'PUT',
        _api.url('/api/reports/$reportId/resolution'),
        fields: {'note': ?note},
        fileField: 'resolutionPhoto',
        fileBytes: photo.bytes,
        fileContentType: photo.contentType,
        fileName: photoFileName(photo.contentType),
      ),
    );
    return switch (response) {
      ApiSuccess() => const ReportResolved(),
      ApiError(:final status, :final message)
          when rejectedStatuses.contains(status) =>
        ReportResolveRejected(message),
      ApiError() || ApiUnreachable() => const ReportResolveFailed(),
    };
  }
}
