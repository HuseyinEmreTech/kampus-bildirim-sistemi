import 'dart:async';

import 'package:campus_application/campus_application.dart';
import 'package:campus_domain/campus_domain.dart' show Failure, Success;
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

/// `PUT /api/reports/{id}/resolution`: görevli bildirimi "çözüldü" işaretler.
/// İstek `multipart/form-data`: `resolutionPhoto` (zorunlu, Rule 04) ve
/// `note` (isteğe bağlı). Fotoğraf [LocalFileStorage] ile kaydedilir (tür
/// imzadan, 5 MB sınırı, EXIF temizlenir); kurallar [ReportResolveUseCase]'te.
class ReportResolutionEndpoint {
  ReportResolutionEndpoint({
    required this._resolveReport,
    required this._photos,
    this.bodyTimeout = bodyReadTimeout,
  });

  final ReportResolveUseCase _resolveReport;
  final LocalFileStorage _photos;

  /// Gövdenin iki parçası arasında beklenen en uzun süre.
  final Duration bodyTimeout;

  /// Çözüm notunun en büyük boyutu (bayt).
  static const maxNoteBytes = 2000;
  static const photoField = 'resolutionPhoto';
  static const noteField = 'note';

  Router get router => Router()
    ..put(
      '/api/reports/<id>/resolution',
      const Pipeline().addMiddleware(requireRole('Staff')).addHandler(_resolve),
    );

  Future<Response> _resolve(Request request) async {
    final reportId = request.params['id']!;
    final boundary = multipartBoundary(request);
    if (boundary == null) {
      return validationError(
        'İstek multipart/form-data olmalı.',
        'content-type',
      );
    }

    StoredPhoto? photo;
    String? note;
    Response? rejected;
    try {
      await for (final part in formParts(
        request,
        boundary,
        idleTimeout: bodyTimeout,
      )) {
        if (part.name == noteField && rejected == null) {
          (note, rejected) = await _readNote(part);
        } else if (part.name == photoField &&
            photo == null &&
            rejected == null) {
          (photo, rejected) = await _savePhoto(reportId, part);
        } else {
          await part.body.drain<void>();
        }
      }
    } on MimeMultipartException {
      rejected = malformedBody();
    } on TimeoutException {
      rejected = bodyTimedOut();
    }

    if (rejected != null) {
      await _discard(photo);
      return rejected;
    }

    final user = currentUser(request);
    final result = await _resolveReport.execute(
      ResolveReportCommand(
        reportId: reportId,
        assigneeId: user.userId,
        role: user.role,
        resolutionPhotoUrl: photo?.url,
        resolutionPhotoContentType: photo?.contentType,
        resolutionPhotoSizeBytes: photo?.sizeBytes,
        note: note,
      ),
    );
    switch (result) {
      case Success():
        return jsonResponse(200, {'reportId': reportId, 'status': 'Cozuldu'});
      case Failure(:final error):
        // Kural reddettiyse kaydedilen fotoğraf diskte sahipsiz kalmasın.
        await _discard(photo);
        return appErrorResponse(error);
    }
  }

  /// Notu okur; [maxNoteBytes]'ı aşarsa not yerine 400 yanıtı döner.
  Future<(String?, Response?)> _readNote(FormPart part) async {
    final note = await readTextField(part.body, maxNoteBytes);
    if (note == null) {
      return (
        null,
        validationError('Not en fazla $maxNoteBytes bayt olabilir.', 'note'),
      );
    }
    return (note, null);
  }

  /// Sonuç fotoğrafını kaydeder; depo reddederse kayıt yerine 400 yanıtı döner.
  Future<(StoredPhoto?, Response?)> _savePhoto(
    String reportId,
    FormPart part,
  ) async {
    final saved = await _photos.save(
      reportId,
      part.body,
      part.contentType ?? '',
    );
    return switch (saved) {
      PhotoSaved(photo: final stored) => (stored, null),
      PhotoRejected(:final reason) => (null, photoRejected(reason, photoField)),
    };
  }

  Future<void> _discard(StoredPhoto? photo) async {
    if (photo != null) await _photos.delete(photo.url);
  }
}
