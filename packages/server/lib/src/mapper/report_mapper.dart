import 'package:campus_application/campus_application.dart';
import 'package:campus_contracts/campus_contracts.dart';
import 'package:campus_domain/campus_domain.dart' show Category, ReportStatus;

/// Uygulama katmanının liste sonucunu sözleşme DTO'larıyla API yanıtına
/// çevirir (campus_contracts, ADR-09 / #305).
Map<String, Object?> reportPageToJson(Paginated<ReportSummary> page) =>
    PageDto<ReportListItemDto>(
      items: [for (final report in page.items) reportSummaryToDto(report)],
      page: page.page,
      pageSize: page.pageSize,
      total: page.total,
    ).toJson(itemToJson: (item) => item.toJson());

ReportListItemDto reportSummaryToDto(ReportSummary report) => ReportListItemDto(
  reportId: report.reportId,
  category: report.category,
  description: report.description,
  status: report.status,
  place: report.place,
  buildingName: report.buildingName,
  photoUrl: report.photoUrl,
  assigneeId: report.assigneeId,
  createdAt: report.createdAt,
);

Map<String, Object?> reportSummaryToJson(ReportSummary report) =>
    reportSummaryToDto(report).toJson();

/// Bildirim detayı (#159). Sonuç fotoğrafı ve notu yalnızca çözülen
/// bildirimde yer alır.
Map<String, Object?> reportDetailToJson(ReportDetailView detail) =>
    reportDetailToDto(detail).toJson();

ReportDetailDto reportDetailToDto(ReportDetailView detail) {
  final report = detail.report;
  final resolved = report.status == ReportStatus.cozuldu;
  return ReportDetailDto(
    reportId: report.id.value,
    category: _categoryText(report.category),
    description: report.description,
    status: _statusText(report.status),
    place: report.location.place,
    buildingName: detail.buildingName,
    photoUrl: report.photo.url,
    createdAt: report.createdAt,
    history: [
      for (final change in detail.history)
        StatusChangeDto(
          status: _statusText(change.status),
          changedAt: change.changedAt,
          note: change.note,
        ),
    ],
    resolutionPhotoUrl: resolved ? report.resolutionPhoto?.url : null,
    resolutionNote: resolved ? report.resolutionNote : null,
  );
}

// API'deki yazım (05-api-design): liste uçlarıyla aynı.
String _statusText(ReportStatus status) => switch (status) {
  ReportStatus.yeni => 'Yeni',
  ReportStatus.ustlenildi => 'Ustlenildi',
  ReportStatus.cozuldu => 'Cozuldu',
};

String _categoryText(Category category) => switch (category) {
  Category.ariza => 'Ariza',
  Category.temizlik => 'Temizlik',
  Category.guvenlik => 'Guvenlik',
  Category.diger => 'Diger',
};
