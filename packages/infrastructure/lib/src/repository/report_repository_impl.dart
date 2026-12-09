import 'package:postgres/postgres.dart' show TxSession;

import '../database/database.dart';
import '../database/paging.dart';
import '../database/uuid_format.dart';

/// `assign` sonucu. Application'daki `AppError` (#15) gelince ona çevrilecek.
enum AssignOutcome { assigned, alreadyAssigned, invalidTransition, notFound }

/// `resolve` sonucu. Application'daki `AppError` (#15) gelince ona çevrilecek.
enum ResolveOutcome { resolved, notAssignee, invalidTransition, notFound }

/// Bildirim ve sonuç fotoğrafı. Domain'deki `Photo` (#15) gelince onunla değişecek.
typedef ReportPhoto = ({String url, String contentType, int sizeBytes});

/// Öğrencinin açtığı yeni bildirim. Domain'deki `Report` (#15) gelince onunla değişecek.
/// Kuralları (Rule 01, Rule 06) service kontrol eder; burada yalnızca kayıt var.
typedef NewReport = ({
  String reporterId,
  String category,
  String description,
  ReportPhoto photo,
  double latitude,
  double longitude,
  String? place,
  String locationSource,
  String? buildingId,
});

/// Bildirim detayı: bildirenin, görevlinin ve binanın adlarıyla birlikte.
typedef ReportDetail = ({
  String reportId,
  String reporterId,
  String reporterName,
  String? assigneeId,
  String? assigneeName,
  String category,
  String description,
  ReportPhoto photo,
  double latitude,
  double longitude,
  String? place,
  String locationSource,
  String? buildingId,
  String? buildingName,
  String status,
  DateTime createdAt,
  DateTime? takenAt,
  DateTime? resolvedAt,
  ReportPhoto? resolutionPhoto,
  String? resolutionNote,
});

/// Liste süzgeci; boş alan "hepsi" demek. Öğrenci yalnızca kendi bildirimlerini
/// görür (Rule 01): service öğrenci için [reporterId]'yi her zaman doldurur.
typedef ReportFilter = ({
  String? status,
  String? category,
  String? assigneeId,
  String? reporterId,
  String? buildingId,
});

/// Liste ekranındaki bir bildirim kartı. Application'daki `ReportSummary` ile
/// adı çakışmasın diye `ReportListRow`.
typedef ReportListRow = ({
  String reportId,
  String category,
  String description,
  String status,
  String? place,
  String? buildingName,
  String photoUrl,
  String? assigneeId,
  DateTime createdAt,
});

/// Durum geçmişinin bir satırı. İlk satırda [fromStatus] boştur (bildirim açıldı).
typedef StatusChange = ({
  String? fromStatus,
  String toStatus,
  String changedById,
  String changedByName,
  DateTime changedAt,
  String? note,
});

/// Bildirimlerin PostgreSQL tarafı. `ReportRepository` arayüzü (#15) gelince onu uygular.
class ReportRepositoryImpl {
  ReportRepositoryImpl(this._db);

  final Database _db;

  // Rule 02: koşul UPDATE'in içinde. Aynı anda gelen iki istekten PostgreSQL satırı
  // yalnızca birine değiştirtir; ikincisi koşulu sağlamadığı için 0 satır değiştirir.
  static const _assignSql = r'''
UPDATE reports
SET assignee_id = $2, taken_at = NOW(), status = 'Ustlenildi'
WHERE report_id = $1 AND assignee_id IS NULL AND status = 'Yeni'
''';

  // Rule 03: yalnızca üstlenen görevli, yalnızca `Ustlenildi` iken çözebilir.
  static const _resolveSql = r'''
UPDATE reports
SET status = 'Cozuldu', resolved_at = NOW(), resolution_photo_url = $3,
  resolution_photo_content_type = $4, resolution_photo_size_bytes = $5,
  resolution_note = $6
WHERE report_id = $1 AND assignee_id = $2 AND status = 'Ustlenildi'
RETURNING reporter_id::text
''';

  static const _createSql = r'''
INSERT INTO reports (report_id, reporter_id, category, description, photo_url,
  photo_content_type, photo_size_bytes, latitude, longitude, place,
  location_source, building_id)
VALUES (COALESCE($12::uuid, gen_random_uuid()), $1, $2, $3, $4, $5, $6, $7, $8,
  $9, $10, $11)
RETURNING report_id::text
''';

  // Bildireni ve binayı her zaman, görevliyi varsa getirir (LEFT JOIN).
  static const _detailSql = r'''
SELECT r.report_id::text, r.reporter_id::text, reporter.full_name,
  r.assignee_id::text, assignee.full_name, r.category, r.description,
  r.photo_url, r.photo_content_type, r.photo_size_bytes, r.latitude,
  r.longitude, r.place, r.location_source, r.building_id::text, b.name,
  r.status, r.created_at, r.taken_at, r.resolved_at, r.resolution_photo_url,
  r.resolution_photo_content_type, r.resolution_photo_size_bytes,
  r.resolution_note
FROM reports r
JOIN users reporter ON reporter.user_id = r.reporter_id
LEFT JOIN users assignee ON assignee.user_id = r.assignee_id
LEFT JOIN buildings b ON b.building_id = r.building_id
WHERE r.report_id = $1
''';

  // Boş süzgeç koşulu kendini devre dışı bırakır (`$1 IS NULL OR ...`); SQL sabit
  // kalır, metin birleştirme gerekmez. Sayfalama `page`/`pageSize` (05-api-design):
  // aynı zamanda açılanlar için kimlik ikinci sıralama ölçütü, böylece sayfalar
  // arasında satır kaymaz.
  //
  // DİKKAT: bu sorgu adlı hazır ifadeye (`prepare`) çevrilmemeli. `Pool.execute` adsız
  // ifade kullanır, bu yüzden PostgreSQL her çalıştırmada gerçek değerlere göre özel
  // plan kurar ve seçici süzgeçte uygun indeksi (ör. `idx_reports_reporter`) seçer.
  // Adlı hazır ifade birkaç çalıştırmadan sonra genel plana geçebilir; genel planda
  // `$n IS NULL OR ...` kalıbı indeks koşulu olamaz, sorgu zaman indeksini yürüyüp
  // satırları süzer. Ölçüm (2 Aralık, PostgreSQL 18, 50.000 bildirim, 3 bildirimi olan
  // öğrencinin listesi): özel plan 0,03 ms, genel plan 7,7 ms. Süzgeçsiz listede fark
  // yok (ikisi de `idx_reports_created` ile 0,1 ms'nin altında). Ayrıntı ve ilk bulgu:
  // proje-bilgileri/kayitlar/2026-10-23-sql-inceleme.md (Bulgu 1).
  static const _listSql = r'''
SELECT r.report_id::text, r.category, r.description, r.status, r.place, b.name,
  r.photo_url, r.assignee_id::text, r.created_at
FROM reports r
LEFT JOIN buildings b ON b.building_id = r.building_id
WHERE ($1::text IS NULL OR r.status = $1::text)
  AND ($2::text IS NULL OR r.category = $2::text)
  AND ($3::uuid IS NULL OR r.assignee_id = $3::uuid)
  AND ($4::uuid IS NULL OR r.reporter_id = $4::uuid)
  AND ($5::uuid IS NULL OR r.building_id = $5::uuid)
ORDER BY r.created_at DESC, r.report_id DESC
LIMIT $6 OFFSET $7
''';

  // [_listSql] ile aynı süzgeç; sayfadan bağımsız toplam (API'deki `total`).
  static const _countSql = r'''
SELECT count(*) FROM reports r
WHERE ($1::text IS NULL OR r.status = $1::text)
  AND ($2::text IS NULL OR r.category = $2::text)
  AND ($3::uuid IS NULL OR r.assignee_id = $3::uuid)
  AND ($4::uuid IS NULL OR r.reporter_id = $4::uuid)
  AND ($5::uuid IS NULL OR r.building_id = $5::uuid)
''';

  // Eskiden yeniye; her işlem kendi NOW() değerini yazdığı için sıra doğru çıkar.
  // Zamanlar eşitse sıra kararlı kalsın diye ikinci ölçüt kimliktir (rastgele UUID:
  // sıra sabit olur ama eşit zamanlı satırların gerçek sırasını vermez).
  static const _historySql = r'''
SELECT h.from_status, h.to_status, h.changed_by::text, u.full_name,
  h.changed_at, h.note
FROM status_history h
JOIN users u ON u.user_id = h.changed_by
WHERE h.report_id = $1
ORDER BY h.changed_at, h.status_history_id
''';

  static const _insertHistorySql = r'''
INSERT INTO status_history (report_id, from_status, to_status, changed_by, note)
VALUES ($1, $2, $3, $4, $5)
''';

  static const _insertResolvedNotificationSql = r'''
INSERT INTO notifications (user_id, report_id, type, message)
VALUES ($1, $2, 'ReportResolved', $3)
''';

  static const _resolvedMessage = 'Bildiriminiz çözüldü.';

  static const _statusSql = r'SELECT status FROM reports WHERE report_id = $1';

  static const _statusAndAssigneeSql =
      r'SELECT status, assignee_id::text FROM reports WHERE report_id = $1';

  /// Bildirimi `Yeni` olarak kaydeder ve kimliğini döner. İlk durum geçmişi satırı
  /// (boş → `Yeni`) aynı işlemde yazılır. Bina kimliğinin var olduğunu service
  /// önceden `BuildingRepositoryImpl.findById` ile denetler. Kimliği domain ürettiyse
  /// [reportId] ile verilir; verilmezse veritabanı üretir.
  Future<String> create(NewReport report, {String? reportId}) =>
      _db.transaction((tx) async {
        final rows = await tx.execute(
          _createSql,
          parameters: [
            report.reporterId,
            report.category,
            report.description,
            report.photo.url,
            report.photo.contentType,
            report.photo.sizeBytes,
            report.latitude,
            report.longitude,
            report.place,
            report.locationSource,
            report.buildingId,
            reportId,
          ],
        );
        final savedId = rows.single.single! as String;
        await _insertHistory(tx, savedId, null, 'Yeni', report.reporterId);
        return savedId;
      });

  /// [reportId] UUID değilse ya da bildirim yoksa `null`. Yetki burada denetlenmez:
  /// öğrenci yalnızca kendi bildirimini görür (Rule 01), service [ReportDetail.reporterId]
  /// alanına bakar.
  Future<ReportDetail?> findById(String reportId) async {
    if (!isUuid(reportId)) return null;
    final rows = await _db.execute(_detailSql, [reportId]);
    if (rows.isEmpty) return null;
    return _toDetail(rows.single);
  }

  /// [filter]'a uyan bildirimler, yeniden eskiye. [offset] kadarını atlar, en çok
  /// [limit] tane döner. Sayfa geçersizse ya da süzgeçteki bir kimlik UUID değilse
  /// boş liste döner: hiçbir bildirim eşleşmez, veritabanına gidilmez.
  Future<List<ReportListRow>> list(
    ReportFilter filter, {
    required int limit,
    required int offset,
  }) async {
    if (!isValidPage(limit, offset)) return const [];
    if (!_isUuidOrNull(filter.assigneeId) ||
        !_isUuidOrNull(filter.reporterId) ||
        !_isUuidOrNull(filter.buildingId)) {
      return const [];
    }
    final rows = await _db.execute(_listSql, [
      filter.status,
      filter.category,
      filter.assigneeId,
      filter.reporterId,
      filter.buildingId,
      limit,
      offset,
    ]);
    return [
      for (final [
            reportId,
            category,
            description,
            status,
            place,
            buildingName,
            photoUrl,
            assigneeId,
            createdAt,
          ]
          in rows)
        (
          reportId: reportId! as String,
          category: category! as String,
          description: description! as String,
          status: status! as String,
          place: place as String?,
          buildingName: buildingName as String?,
          photoUrl: photoUrl! as String,
          assigneeId: assigneeId as String?,
          createdAt: createdAt! as DateTime,
        ),
    ];
  }

  /// [filter]'a uyan bütün bildirimlerin sayısı; sayfa sayısı bundan hesaplanır.
  /// Süzgeçteki bir kimlik UUID değilse hiçbir bildirim eşleşmez: 0.
  Future<int> count(ReportFilter filter) async {
    if (!_isUuidOrNull(filter.assigneeId) ||
        !_isUuidOrNull(filter.reporterId) ||
        !_isUuidOrNull(filter.buildingId)) {
      return 0;
    }
    final rows = await _db.execute(_countSql, [
      filter.status,
      filter.category,
      filter.assigneeId,
      filter.reporterId,
      filter.buildingId,
    ]);
    return rows.single.single! as int;
  }

  /// Bildirimin durum geçmişi, eskiden yeniye. [reportId] UUID değilse ya da
  /// bildirim yoksa boş liste. Service önce [findById] ile yetkiyi denetler.
  Future<List<StatusChange>> findHistory(String reportId) async {
    if (!isUuid(reportId)) return const [];
    final rows = await _db.execute(_historySql, [reportId]);
    return [
      for (final [from, to, changedById, changedByName, changedAt, note]
          in rows)
        (
          fromStatus: from as String?,
          toStatus: to! as String,
          changedById: changedById! as String,
          changedByName: changedByName! as String,
          changedAt: changedAt! as DateTime,
          note: note as String?,
        ),
    ];
  }

  bool _isUuidOrNull(String? id) => id == null || isUuid(id);

  ReportDetail _toDetail(List<Object?> row) {
    final [
      reportId,
      reporterId,
      reporterName,
      assigneeId,
      assigneeName,
      category,
      description,
      photoUrl,
      photoType,
      photoSize,
      latitude,
      longitude,
      place,
      locationSource,
      buildingId,
      buildingName,
      status,
      createdAt,
      takenAt,
      resolvedAt,
      resolutionUrl,
      resolutionType,
      resolutionSize,
      resolutionNote,
    ] = row;
    return (
      reportId: reportId! as String,
      reporterId: reporterId! as String,
      reporterName: reporterName! as String,
      assigneeId: assigneeId as String?,
      assigneeName: assigneeName as String?,
      category: category! as String,
      description: description! as String,
      photo: (
        url: photoUrl! as String,
        contentType: photoType! as String,
        sizeBytes: photoSize! as int,
      ),
      latitude: latitude! as double,
      longitude: longitude! as double,
      place: place as String?,
      locationSource: locationSource! as String,
      buildingId: buildingId as String?,
      buildingName: buildingName as String?,
      status: status! as String,
      createdAt: createdAt! as DateTime,
      takenAt: takenAt as DateTime?,
      resolvedAt: resolvedAt as DateTime?,
      // Veritabanı kuralı: sonuç fotoğrafının alanları ya hep dolu ya hep boş.
      resolutionPhoto: resolutionUrl == null
          ? null
          : (
              url: resolutionUrl as String,
              contentType: resolutionType! as String,
              sizeBytes: resolutionSize! as int,
            ),
      resolutionNote: resolutionNote as String?,
    );
  }

  /// [assigneeId] görevlisini bildirime atar; yalnızca `Yeni` ve görevlisiz bildirimde olur.
  /// Durum değişimi ve durum geçmişi aynı işlemde yazılır: biri olmazsa ikisi de olmaz.
  Future<AssignOutcome> assign(String reportId, String assigneeId) async {
    if (!isUuid(reportId)) return AssignOutcome.notFound;
    final assigned = await _db.transaction((tx) async {
      final result = await tx.execute(
        _assignSql,
        parameters: [reportId, assigneeId],
      );
      if (result.affectedRows != 1) return false;
      await _insertHistory(tx, reportId, 'Yeni', 'Ustlenildi', assigneeId);
      return true;
    });
    if (assigned) return AssignOutcome.assigned;
    return _whyNotAssigned(reportId);
  }

  // Satır değişmediyse nedenini bulur. Veritabanı kuralına göre `Yeni` olmayan
  // bildirimin görevlisi vardır: `Ustlenildi` başkası almış, `Cozuldu` geçiş geçersiz.
  Future<AssignOutcome> _whyNotAssigned(String reportId) async {
    final rows = await _db.execute(_statusSql, [reportId]);
    if (rows.isEmpty) return AssignOutcome.notFound;
    final status = rows.single.single;
    if (status == 'Cozuldu') return AssignOutcome.invalidTransition;
    return AssignOutcome.alreadyAssigned;
  }

  /// Bildirimi [photo] ile çözüldü işaretler; yalnızca üstlenen [assigneeId] yapabilir.
  ///
  /// Rule 04: durum, durum geçmişi ve öğrenciye "çözüldü" bildirimi aynı işlemde yazılır.
  Future<ResolveOutcome> resolve(
    String reportId,
    String assigneeId,
    ReportPhoto photo, {
    String? note,
  }) async {
    if (!isUuid(reportId)) return ResolveOutcome.notFound;
    final resolved = await _db.transaction((tx) async {
      final rows = await tx.execute(
        _resolveSql,
        parameters: [
          reportId,
          assigneeId,
          photo.url,
          photo.contentType,
          photo.sizeBytes,
          note,
        ],
      );
      if (rows.isEmpty) return false;

      final reporterId = rows.single.single! as String;
      await _insertHistory(
        tx,
        reportId,
        'Ustlenildi',
        'Cozuldu',
        assigneeId,
        note: note,
      );
      await tx.execute(
        _insertResolvedNotificationSql,
        parameters: [reporterId, reportId, _resolvedMessage],
      );
      return true;
    });
    if (resolved) return ResolveOutcome.resolved;
    return _whyNotResolved(reportId, assigneeId);
  }

  Future<ResolveOutcome> _whyNotResolved(
    String reportId,
    String assigneeId,
  ) async {
    final rows = await _db.execute(_statusAndAssigneeSql, [reportId]);
    if (rows.isEmpty) return ResolveOutcome.notFound;
    final [status, currentAssignee] = rows.single;
    if (status == 'Ustlenildi' && currentAssignee != assigneeId) {
      return ResolveOutcome.notAssignee;
    }
    return ResolveOutcome.invalidTransition;
  }

  Future<void> _insertHistory(
    TxSession tx,
    String reportId,
    String? from,
    String to,
    String changedBy, {
    String? note,
  }) => tx.execute(
    _insertHistorySql,
    parameters: [reportId, from, to, changedBy, note],
  );
}
