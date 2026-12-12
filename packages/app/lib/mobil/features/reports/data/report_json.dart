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

/// Liste yanıtındaki bir bildirimi okur (sunucu `reportSummaryToJson`):
/// `reportId, category, description, status, place, buildingName, photoUrl,
/// createdAt`. Biçim beklenenden farklıysa `null`. [photoUrlOf] göreli
/// fotoğraf yolunu tam adrese çevirir; [photoHeaders] küçük resim istenirken
/// gönderilecek başlıklardır (sunucu `/files/...` için Bearer ister).
ReportListItem? reportListItemFromJson(
  Map<String, Object?> json, {
  required String Function(String path) photoUrlOf,
  Map<String, String> photoHeaders = const {},
}) {
  if (json case {
    'reportId': final String id,
    'category': final String categoryValue,
    'status': final String statusValue,
    'createdAt': final String createdAtValue,
  }) {
    final category = _categoryFrom(categoryValue);
    final status = _statusFrom(statusValue);
    final createdAt = DateTime.tryParse(createdAtValue)?.toLocal();
    if (category == null || status == null || createdAt == null) return null;
    final photoUrl = json['photoUrl'];
    final description = json['description'];
    return ReportListItem(
      id: id,
      category: category,
      status: status,
      place: _placeOf(json),
      createdAt: createdAt,
      description: description is String ? description : null,
      imageUrl: photoUrl is String ? photoUrlOf(photoUrl) : null,
      imageHeaders: photoHeaders,
    );
  }
  return null;
}

/// Yer tarifi yoksa bina adı; ikisi de yoksa boş.
String _placeOf(Map<String, Object?> json) {
  final place = json['place'];
  if (place is String && place.isNotEmpty) return place;
  final building = json['buildingName'];
  return building is String ? building : '';
}

/// Sayfalı yanıtın (`{ items: [...] }`) bildirimlerini okur; biçim farklıysa
/// ya da bir öğe okunamazsa `null`.
List<ReportListItem>? reportItemsFromJson(
  Object? body, {
  required String Function(String path) photoUrlOf,
  Map<String, String> photoHeaders = const {},
}) {
  if (body case {'items': final List<Object?> items}) {
    final reports = <ReportListItem>[];
    for (final item in items) {
      if (item is! Map<String, Object?>) return null;
      final report = reportListItemFromJson(
        item,
        photoUrlOf: photoUrlOf,
        photoHeaders: photoHeaders,
      );
      if (report == null) return null;
      reports.add(report);
    }
    return reports;
  }
  return null;
}

/// Detay yanıtını okur (sunucu `reportDetailToJson`): liste alanları,
/// `history` (`status, changedAt, note`) ve çözüldüyse `resolutionPhotoUrl`,
/// `resolutionNote`. Biçim beklenenden farklıysa `null`.
ReportDetail? reportDetailFromJson(
  Object? body, {
  required String Function(String path) photoUrlOf,
  required Map<String, String> photoHeaders,
}) {
  if (body is! Map<String, Object?>) return null;
  if (body case {
    'reportId': final String id,
    'category': final String categoryValue,
    'status': final String statusValue,
    'description': final String description,
    'photoUrl': final String photoUrl,
    'createdAt': final String createdAtValue,
    'history': final List<Object?> historyJson,
  }) {
    final category = _categoryFrom(categoryValue);
    final status = _statusFrom(statusValue);
    final createdAt = DateTime.tryParse(createdAtValue);
    final history = _historyFrom(historyJson);
    if (category == null ||
        status == null ||
        createdAt == null ||
        history == null) {
      return null;
    }
    final resolutionPhoto = body['resolutionPhotoUrl'];
    final resolutionNote = body['resolutionNote'];
    return ReportDetail(
      id: id,
      category: category,
      status: status,
      description: description,
      place: _placeOf(body),
      createdAt: createdAt,
      photoUrl: photoUrlOf(photoUrl),
      history: history,
      resolution: resolutionPhoto is String
          ? Resolution(
              photoUrl: photoUrlOf(resolutionPhoto),
              note: resolutionNote is String ? resolutionNote : null,
            )
          : null,
      photoHeaders: photoHeaders,
    );
  }
  return null;
}

/// Durum geçmişini okur; bir öğe okunamazsa `null`.
List<StatusChange>? _historyFrom(List<Object?> items) {
  final history = <StatusChange>[];
  for (final item in items) {
    if (item case {
      'status': final String statusValue,
      'changedAt': final String changedAtValue,
    }) {
      final status = _statusFrom(statusValue);
      final changedAt = DateTime.tryParse(changedAtValue);
      if (status == null || changedAt == null) return null;
      final note = item['note'];
      history.add(
        StatusChange(
          to: status,
          changedAt: changedAt,
          note: note is String ? note : null,
        ),
      );
    } else {
      return null;
    }
  }
  return history;
}
