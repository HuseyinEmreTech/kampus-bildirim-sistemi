import '../../../shared/api/api_client.dart';
import 'report_detail_source.dart';
import 'report_json.dart';

/// Bildirim yok ya da kullanıcı göremez (Rule 01).
const _notFound = 404;

/// Bildirim detayı: `GET /api/reports/{id}`. Fotoğraflar (`/files/...`) tam
/// adrese çevrilir ve `Authorization` başlığıyla istenir.
class HttpReportDetailSource implements ReportDetailSource {
  HttpReportDetailSource(this._api);

  final ApiClient _api;

  @override
  Future<ReportDetailResult> fetch(String reportId) async {
    final response = await _api.get('/api/reports/$reportId');
    return switch (response) {
      ApiSuccess(:final body) => switch (reportDetailFromJson(
        body,
        photoUrlOf: (path) => _api.url(path).toString(),
        photoHeaders: _api.authHeaders,
      )) {
        final detail? => ReportDetailLoaded(detail),
        null => const ReportDetailFailed(),
      },
      ApiError(status: _notFound) => const ReportDetailNotFound(),
      ApiError() || ApiUnreachable() => const ReportDetailFailed(),
    };
  }
}
