import 'package:campus_contracts/campus_contracts.dart';

import 'report_detail.dart';
import 'report_list_item.dart';

/// Kategorinin API'deki yazılışı (05-api-design: `Ariza, Temizlik, Guvenlik,
/// Diger`).
String categoryToJson(ReportCategory category) => switch (category) {
  ReportCategory.ariza => 'Ariza',
  ReportCategory.temizlik => 'Temizlik',
  ReportCategory.guvenlik => 'Guvenlik',
  ReportCategory.diger => 'Diger',
};

/// Durumun API'deki yazılışı (`Yeni, Ustlenildi, Cozuldu`).
String statusToJson(ReportStatus status) => switch (status) {
  ReportStatus.yeni => 'Yeni',
  ReportStatus.ustlenildi => 'Ustlenildi',
  ReportStatus.cozuldu => 'Cozuldu',
};

ReportCategory? _categoryFrom(String value) => ReportCategory.values
    .where((category) => categoryToJson(category) == value)
    .firstOrNull;

ReportStatus? _statusFrom(String value) => ReportStatus.values
    .where((status) => statusToJson(status) == value)
    .firstOrNull;

/// Liste yanıtındaki bir bildirimi sözleşme DTO'suyla (`ReportListItemDto`,
/// campus_contracts) okur. Biçim beklenenden farklıysa `null`. [photoUrlOf]
/// göreli fotoğraf yolunu tam adrese çevirir; [photoHeaders] küçük resim
/// istenirken gönderilecek başlıklardır (sunucu `/files/...` için Bearer ister).
ReportListItem? reportListItemFromJson(
  Map<String, Object?> json, {
  required String Function(String path) photoUrlOf,
  Map<String, String> photoHeaders = const {},
}) => _reportListItemFromDto(
  ReportListItemDto.fromJson(json),
  photoUrlOf: photoUrlOf,
  photoHeaders: photoHeaders,
);

ReportListItem? _reportListItemFromDto(
  ReportListItemDto? dto, {
  required String Function(String path) photoUrlOf,
  required Map<String, String> photoHeaders,
}) {
  if (dto == null) return null;
  final category = _categoryFrom(dto.category);
  final status = _statusFrom(dto.status);
  if (category == null || status == null) return null;
  final photoUrl = dto.photoUrl;
  return ReportListItem(
    id: dto.reportId,
    category: category,
    status: status,
    place: _placeOf(dto.place, dto.buildingName),
    createdAt: dto.createdAt.toLocal(),
    description: dto.description,
    imageUrl: photoUrl == null ? null : photoUrlOf(photoUrl),
    imageHeaders: photoHeaders,
  );
}

/// Yer tarifi yoksa bina adı; ikisi de yoksa boş.
String _placeOf(String? place, String? buildingName) {
  if (place != null && place.isNotEmpty) return place;
  return buildingName ?? '';
}

/// Sayfalı yanıtın (`{ items: [...] }`) bildirimlerini okur; biçim farklıysa
/// ya da bir öğe okunamazsa `null`.
List<ReportListItem>? reportItemsFromJson(
  Object? body, {
  required String Function(String path) photoUrlOf,
  Map<String, String> photoHeaders = const {},
}) {
  if (body is! Map<String, Object?>) return null;
  final page = PageDto.fromJson<ReportListItemDto>(
    body,
    itemFromJson: ReportListItemDto.fromJson,
  );
  if (page == null) return null;
  final reports = <ReportListItem>[];
  for (final dto in page.items) {
    final report = _reportListItemFromDto(
      dto,
      photoUrlOf: photoUrlOf,
      photoHeaders: photoHeaders,
    );
    if (report == null) return null;
    reports.add(report);
  }
  return reports;
}

/// Detay yanıtını sözleşme DTO'suyla (`ReportDetailDto`) okur: liste alanları,
/// `history` ve çözüldüyse `resolutionPhotoUrl`, `resolutionNote`. Biçim
/// beklenenden farklıysa `null`.
ReportDetail? reportDetailFromJson(
  Object? body, {
  required String Function(String path) photoUrlOf,
  required Map<String, String> photoHeaders,
}) {
  if (body is! Map<String, Object?>) return null;
  final dto = ReportDetailDto.fromJson(body);
  if (dto == null) return null;
  final category = _categoryFrom(dto.category);
  final status = _statusFrom(dto.status);
  final photoUrl = dto.photoUrl;
  if (category == null || status == null || photoUrl == null) return null;
  final history = <StatusChange>[];
  for (final change in dto.history) {
    final to = _statusFrom(change.status);
    if (to == null) return null;
    history.add(
      StatusChange(to: to, changedAt: change.changedAt, note: change.note),
    );
  }
  final resolutionPhoto = dto.resolutionPhotoUrl;
  return ReportDetail(
    id: dto.reportId,
    category: category,
    status: status,
    description: dto.description,
    place: _placeOf(dto.place, dto.buildingName),
    createdAt: dto.createdAt,
    photoUrl: photoUrlOf(photoUrl),
    history: history,
    resolution: resolutionPhoto == null
        ? null
        : Resolution(
            photoUrl: photoUrlOf(resolutionPhoto),
            note: dto.resolutionNote,
          ),
    photoHeaders: photoHeaders,
  );
}
