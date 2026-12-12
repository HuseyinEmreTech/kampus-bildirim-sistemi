import 'dart:async';

import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart'
    show Failure, ReportId, Success;
import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:mime/mime.dart' show MimeMultipartException;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../exception/exception_mapper.dart';
import '../http/json_http.dart';
import '../http/multipart.dart';
import '../http/photo_responses.dart';
import '../middleware/auth_middleware.dart';
import '../middleware/role_guard_middleware.dart';

/// `POST /api/reports`: öğrenci yeni bildirim oluşturur. İstek
/// `multipart/form-data`: `photo`, `category`, `description`,
/// `locationSource` (`Gps` ya da `Building`), `latitude`/`longitude` (Gps)
/// veya `buildingId` (Building), isteğe bağlı `place`. Kurallar
/// [ReportCreateUseCase]'te (Report.create); burası alanları okur, fotoğrafı
/// kaydeder ve bina kaynağında binanın var olduğunu denetler (Rule 06).
class ReportCreationEndpoint {
  ReportCreationEndpoint({
    required this._createReport,
    required this._photos,
    required this._buildings,
    this.bodyTimeout = bodyReadTimeout,
  });

  final ReportCreateUseCase _createReport;
  final LocalFileStorage _photos;
  final BuildingRepositoryImpl _buildings;

  /// Gövdenin iki parçası arasında beklenen en uzun süre.
  final Duration bodyTimeout;

  /// Metin alanlarının en büyük boyutu (bayt). Açıklama en fazla 500
  /// karakterdir; Türkçe harfler 2 bayt tuttuğu için pay bırakıldı.
  static const maxFieldBytes = 2000;
  static const photoField = 'photo';
  static const textFields = {
    'category',
    'description',
    'locationSource',
    'latitude',
    'longitude',
    'place',
    'buildingId',
  };

  Router get router => Router()
    ..post(
      '/api/reports',
      const Pipeline()
          .addMiddleware(requireRole('Student'))
          .addHandler(_create),
    );

  Future<Response> _create(Request request) async {
    final boundary = multipartBoundary(request);
    if (boundary == null) {
      return validationError(
        'İstek multipart/form-data olmalı.',
        'content-type',
      );
    }

    // Kimlik önce üretilir: fotoğraf bu kimlikle klasörlenir ve bildirim de
    // aynı kimlikle kaydedilir; /files/<reportId>/<ad> bildirimi bulur (#304).
    final reportId = ReportId.generate();
    final fields = <String, String>{};
    StoredPhoto? photo;
    Response? rejected;
    try {
      await for (final part in formParts(
        request,
        boundary,
        idleTimeout: bodyTimeout,
      )) {
        if (rejected != null) {
          await part.body.drain<void>();
        } else if (textFields.contains(part.name)) {
          rejected = await _readText(part, fields);
        } else if (part.name == photoField && photo == null) {
          (photo, rejected) = await _savePhoto(part, reportId);
        } else {
          await part.body.drain<void>();
        }
      }
    } on MimeMultipartException {
      rejected = malformedBody();
    } on TimeoutException {
      rejected = bodyTimedOut();
    }

    final response = rejected ?? await _save(request, fields, photo, reportId);
    if (response.statusCode != 201) await _discard(photo);
    return response;
  }

  /// Metin alanını [fields]'a yazar; [maxFieldBytes]'ı aşarsa 400 döner.
  Future<Response?> _readText(FormPart part, Map<String, String> fields) async {
    final value = await readTextField(part.body, maxFieldBytes);
    if (value == null) {
      return validationError('${part.name} çok uzun.', part.name);
    }
    fields[part.name] = value;
    return null;
  }

  /// Fotoğrafı kaydeder; depo reddederse kayıt yerine 400 yanıtı döner.
  Future<(StoredPhoto?, Response?)> _savePhoto(
    FormPart part,
    ReportId reportId,
  ) async {
    final saved = await _photos.save(
      reportId.value,
      part.body,
      part.contentType ?? '',
    );
    return switch (saved) {
      PhotoSaved(photo: final stored) => (stored, null),
      PhotoRejected(:final reason) => (null, photoRejected(reason, photoField)),
    };
  }

  Future<Response> _save(
    Request request,
    Map<String, String> fields,
    StoredPhoto? photo,
    ReportId reportId,
  ) async {
    for (final name in const ['category', 'description', 'locationSource']) {
      if ((fields[name] ?? '').trim().isEmpty) {
        return validationError('$name zorunlu.', name);
      }
    }
    if (photo == null) {
      return validationError('Fotoğraf zorunlu.', photoField);
    }

    final location = await _location(fields);
    if (location is Response) return location;
    final (latitude, longitude) = location as (double, double);

    final result = await _createReport.execute(
      CreateReportCommand(
        reporterId: currentUser(request).userId,
        category: fields['category']!,
        description: fields['description']!,
        photoUrl: photo.url,
        photoContentType: photo.contentType,
        photoSizeBytes: photo.sizeBytes,
        latitude: latitude,
        longitude: longitude,
        locationSource: fields['locationSource']!,
        place: fields['place'],
        buildingId: fields['buildingId'],
        reportId: reportId,
      ),
    );
    return switch (result) {
      Success(value: final id) => jsonResponse(201, {
        'reportId': id.value,
        'status': 'Yeni',
      }),
      Failure(:final error) => appErrorResponse(error),
    };
  }

  /// Gps'te gönderilen koordinatlar; Building'de seçilen binanın
  /// koordinatları. Hata varsa yanıtın kendisi döner.
  Future<Object> _location(Map<String, String> fields) async {
    final source = fields['locationSource']!.trim().toLowerCase();
    if (source != 'gps' && source != 'building') {
      return validationError(
        'locationSource Gps ya da Building olmalı.',
        'locationSource',
      );
    }
    if (source == 'building') {
      final buildingId = fields['buildingId']?.trim() ?? '';
      if (buildingId.isEmpty) {
        return validationError(
          'Bina kaynağında buildingId zorunlu.',
          'buildingId',
        );
      }
      final building = await _buildings.findById(buildingId);
      if (building == null) {
        return errorResponse(
          422,
          'BUILDING_NOT_FOUND',
          'Seçilen bina bulunamadı.',
          details: 'buildingId',
        );
      }
      return (building.latitude, building.longitude);
    }

    final latitude = double.tryParse(fields['latitude'] ?? '');
    if (latitude == null) {
      return validationError('latitude sayı olmalı.', 'latitude');
    }
    final longitude = double.tryParse(fields['longitude'] ?? '');
    if (longitude == null) {
      return validationError('longitude sayı olmalı.', 'longitude');
    }
    return (latitude, longitude);
  }

  Future<void> _discard(StoredPhoto? photo) async {
    if (photo != null) await _photos.delete(photo.url);
  }
}
