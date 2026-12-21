import '../core/domain_error.dart';
import '../core/result.dart';
import '../value_objects/enums.dart';
import '../value_objects/location.dart';
import '../value_objects/photo.dart';
import '../value_objects/report_id.dart';
import '../value_objects/user_id.dart';

/// Yeni bir [Report] oluşturmak için doğrulanmamış girdi değerleri.
final class ReportDraft {
  const ReportDraft({
    required this.reporterId,
    required this.category,
    required this.description,
    required this.photoUrl,
    required this.photoContentType,
    required this.photoSizeBytes,
    required this.latitude,
    required this.longitude,
    required this.locationSource,
    this.place,
    this.buildingId,
    required this.createdAt,
    this.id,
  });

  final String reporterId;
  final String category;
  final String description;
  final String photoUrl;
  final String photoContentType;
  final int photoSizeBytes;
  final double latitude;
  final double longitude;
  final String locationSource;
  final String? place;
  final String? buildingId;
  final DateTime createdAt;
  final ReportId? id;
}

/// Depodan geri kurulan veya durum geçişi sonrası kopyalanan doğrulanmış
/// [Report] alanları.
final class ReportSnapshot {
  const ReportSnapshot({
    required this.id,
    required this.reporterId,
    required this.category,
    required this.description,
    required this.photo,
    required this.location,
    required this.status,
    required this.createdAt,
    this.assigneeId,
    this.takenAt,
    this.resolvedAt,
    this.resolutionPhoto,
    this.resolutionNote,
  });

  final ReportId id;
  final UserId reporterId;
  final UserId? assigneeId;
  final Category category;
  final String description;
  final Photo photo;
  final Location location;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime? takenAt;
  final DateTime? resolvedAt;
  final Photo? resolutionPhoto;
  final String? resolutionNote;
}

final class Report {
  Report._(ReportSnapshot data)
    : id = data.id,
      reporterId = data.reporterId,
      assigneeId = data.assigneeId,
      category = data.category,
      description = data.description,
      photo = data.photo,
      location = data.location,
      status = data.status,
      createdAt = data.createdAt,
      takenAt = data.takenAt,
      resolvedAt = data.resolvedAt,
      resolutionPhoto = data.resolutionPhoto,
      resolutionNote = data.resolutionNote;

  final ReportId id;
  final UserId reporterId;
  final UserId? assigneeId;
  final Category category;
  final String description;
  final Photo photo;
  final Location location;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime? takenAt;
  final DateTime? resolvedAt;
  final Photo? resolutionPhoto;
  final String? resolutionNote;

  static Result<Report, DomainError> create(ReportDraft draft) {
    final reporterResult = UserId.create(draft.reporterId);
    final photoResult = Photo.create(
      url: draft.photoUrl,
      contentType: draft.photoContentType,
      sizeBytes: draft.photoSizeBytes,
    );
    final locationResult = Location.create(
      latitude: draft.latitude,
      longitude: draft.longitude,
      source: draft.locationSource,
      place: draft.place,
      buildingId: draft.buildingId,
    );
    final categoryResult = parseCategory(draft.category);

    final trimmedDescription = draft.description.trim();
    if (trimmedDescription.length < 5 || trimmedDescription.length > 500) {
      return const Failure(
        InvalidDescription('açıklama 5-500 karakter arasında olmalı'),
      );
    }

    return reporterResult.map(
      (reporter) => photoResult.map(
        (photo) => locationResult.map(
          (location) => categoryResult.map((categoryValue) {
            return Success<Report, DomainError>(
              Report._(
                ReportSnapshot(
                  id: draft.id ?? ReportId.generate(),
                  reporterId: reporter,
                  category: categoryValue,
                  description: trimmedDescription,
                  photo: photo,
                  location: location,
                  status: ReportStatus.yeni,
                  createdAt: draft.createdAt,
                ),
              ),
            );
          }, (error) => Failure<Report, DomainError>(error)),
          (error) => Failure<Report, DomainError>(error),
        ),
        (error) => Failure<Report, DomainError>(error),
      ),
      (error) => Failure<Report, DomainError>(error),
    );
  }

  /// Yalnızca depo kullanır: veritabanındaki kayıtlı (doğrulanmış) veriden
  /// nesneyi geri kurar. `create` gibi iş kuralı denetlemez; kurallar yazma
  /// anında ve veritabanı kısıtlarında uygulanır. Kimlik, durum ve zamanlar
  /// olduğu gibi korunur.
  static Report restore(ReportSnapshot snapshot) => Report._(snapshot);

  Result<Report, DomainError> assign({
    required UserId assigneeId,
    required Role role,
    required DateTime takenAt,
  }) {
    if (role != Role.staff) {
      return const Failure(InvalidRole());
    }
    if (status != ReportStatus.yeni) {
      return const Failure(InvalidTransition());
    }
    return Success(
      _copy(
        status: ReportStatus.ustlenildi,
        assigneeId: assigneeId,
        takenAt: takenAt,
      ),
    );
  }

  Result<Report, DomainError> resolve({
    required UserId assigneeId,
    required Role role,
    required Photo resolutionPhoto,
    required DateTime resolvedAt,
    String? note,
  }) {
    if (role != Role.staff) {
      return const Failure(InvalidRole());
    }
    if (status != ReportStatus.ustlenildi) {
      return const Failure(InvalidTransition());
    }
    if (this.assigneeId?.value != assigneeId.value) {
      return const Failure(InvalidTransition());
    }

    return parseResolutionNote(note).map(
      (trimmedNote) => Success<Report, DomainError>(
        _copy(
          status: ReportStatus.cozuldu,
          resolutionPhoto: resolutionPhoto,
          resolutionNote: trimmedNote,
          resolvedAt: resolvedAt,
        ),
      ),
      (error) => Failure<Report, DomainError>(error),
    );
  }

  /// Çözüm notu sınırı (V1 `VARCHAR(500)`).
  static const resolutionNoteMaxLength = 500;

  /// Notu kırpar; sınırı aşarsa [InvalidResolutionNote] döner. Not yazılmadan
  /// önce kullanım senaryosu da buradan geçirir (#209).
  static Result<String?, DomainError> parseResolutionNote(String? note) {
    final trimmedNote = note?.trim();
    if (trimmedNote != null && trimmedNote.length > resolutionNoteMaxLength) {
      return const Failure(
        InvalidResolutionNote(
          'çözüm notu en fazla $resolutionNoteMaxLength karakter olmalı',
        ),
      );
    }
    return Success(trimmedNote);
  }

  Report _copy({
    required ReportStatus status,
    UserId? assigneeId,
    DateTime? takenAt,
    DateTime? resolvedAt,
    Photo? resolutionPhoto,
    String? resolutionNote,
  }) => Report._(
    ReportSnapshot(
      id: id,
      reporterId: reporterId,
      assigneeId: assigneeId ?? this.assigneeId,
      category: category,
      description: description,
      photo: photo,
      location: location,
      status: status,
      createdAt: createdAt,
      takenAt: takenAt ?? this.takenAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolutionPhoto: resolutionPhoto ?? this.resolutionPhoto,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    ),
  );
}
