import 'dart:convert';

import 'package:campus_app/mobil/app/mobil_app.dart';

import 'package:campus_app/mobil/features/auth/data/auth_source.dart';
import 'package:campus_app/mobil/features/auth/data/session.dart';
import 'package:campus_app/mobil/features/notifications/data/notification_item.dart';
import 'package:campus_app/mobil/features/notifications/data/notifications_source.dart';
import 'package:campus_app/mobil/features/reports/data/new_report.dart';
import 'package:campus_app/mobil/features/reports/data/report_assigner.dart';
import 'package:campus_app/mobil/features/reports/data/report_creator.dart';
import 'package:campus_app/mobil/features/reports/data/report_detail.dart';
import 'package:campus_app/mobil/features/reports/data/report_detail_source.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/data/report_resolver.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/data/staff_reports_source.dart';
import 'package:campus_app/mobil/shared/location/location_source.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';

/// Görevli çözünce öğrenciye giden bildirimin metni; sunucudakiyle aynı
/// (`report_repository_impl.dart`), demodan sunucuya geçince değişmesin.
const resolvedNotificationMessage = 'Bildiriminiz çözüldü.';

/// Sunucu hazır olana kadar uygulamayı telefonda çalıştırmak için bellekte
/// duran sahte veri. Bütün ekranlar aynı veriyi paylaşır; uygulama kapanınca
/// sıfırlanır. Gerçek kişi verisi ve şifre yoktur.
class FakeBackend {
  FakeBackend() {
    _seed();
  }

  static const studentId = 'demo-ogrenci';
  static const staffId = 'demo-gorevli';

  final _reports = <_FakeReport>[];
  final _notifications = <NotificationItem>[];
  var _nextId = 1;

  late final AuthSource auth = _FakeAuth();
  late final _student = _FakeStudentReports(this);
  late final _staff = _FakeStaffReports(this);
  ReportsSource get myReports => _student;
  ReportCreator get creator => _student;
  StaffReportsSource get staffReports => _staff;
  ReportAssigner get assigner => _staff;
  ReportResolver get resolver => _staff;
  final PhotoPicker photoPicker = _FakePhotoPicker();
  final LocationProvider gps = _FakeGps();
  final BuildingsSource buildings = _FakeBuildings();
  late final NotificationsSource notifications = _FakeNotifications(this);
  late final ReportDetailSource reportDetail = _FakeReportDetail(this);

  /// Demoda gerçek fotoğraf yok; detay ekranı yerinde kırık resim simgesi
  /// gösterir.
  static const _photoUrl = 'https://ornek.test/demo.jpg';

  /// Demo tarihleri Ekim 2026'nın günleri.
  static DateTime _day(int day) => DateTime(2026, 10, day);

  void _seed() {
    _add(
      studentId,
      ReportCategory.ariza,
      'B Blok 2. kat',
      _day(15),
    ).description = 'Koridor lambası yanmıyor';
    _add(
      'baska-ogrenci',
      ReportCategory.guvenlik,
      'Otopark girişi',
      _day(16),
    ).description = 'Bariyer kapanmıyor';
    final resolved =
        _add(studentId, ReportCategory.temizlik, 'Kütüphane', _day(12))
          ..description = 'Okuma salonunda çöp kutuları taşmış'
          ..status = ReportStatus.cozuldu
          ..assigneeId = staffId
          ..resolution = const Resolution(
            photoUrl: _photoUrl,
            note: 'Çöpler toplandı.',
          );
    resolved.history.addAll([
      StatusChange(to: ReportStatus.ustlenildi, changedAt: _day(12)),
      StatusChange(to: ReportStatus.cozuldu, changedAt: _day(13)),
    ]);
    _notifications.add(
      NotificationItem(
        id: 'n1',
        reportId: resolved.id,
        message: resolvedNotificationMessage,
        createdAt: _day(13),
        isRead: false,
      ),
    );
  }

  _FakeReport _add(
    String reporterId,
    ReportCategory category,
    String place,
    DateTime createdAt,
  ) {
    final report = _FakeReport(
      id: 'r${_nextId++}',
      reporterId: reporterId,
      category: category,
      place: place,
      createdAt: createdAt,
    );
    report.history.add(
      StatusChange(to: ReportStatus.yeni, changedAt: createdAt),
    );
    _reports.add(report);
    return report;
  }

  _FakeReport? _find(String id) =>
      _reports.where((report) => report.id == id).firstOrNull;

  /// En yeni bildirim önde.
  List<ReportListItem> _list(bool Function(_FakeReport report) where) =>
      _reports.where(where).map((r) => r.toItem()).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

/// Demo bildirimi; durumu ve üstlenen görevli değişebilir.
class _FakeReport {
  _FakeReport({
    required this.id,
    required this.reporterId,
    required this.category,
    required this.place,
    required this.createdAt,
  });

  final String id;
  final String reporterId;
  final ReportCategory category;
  final String place;
  final DateTime createdAt;
  ReportStatus status = ReportStatus.yeni;
  String description = '';
  String? assigneeId;
  Resolution? resolution;
  final history = <StatusChange>[];

  ReportListItem toItem() => ReportListItem(
    id: id,
    category: category,
    status: status,
    place: place,
    createdAt: createdAt,
  );

  ReportDetail toDetail() => ReportDetail(
    id: id,
    category: category,
    status: status,
    description: description,
    place: place,
    createdAt: createdAt,
    photoUrl: FakeBackend._photoUrl,
    history: List.of(history),
    resolution: resolution,
  );
}

/// E-posta "gorevli" ile başlıyorsa görevli, değilse öğrenci olarak girer.
class _FakeAuth implements AuthSource {
  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final isStaff = email.startsWith('gorevli');
    return LoginSucceeded(
      Session(
        accessToken: 'demo-erisim',
        refreshToken: 'demo-yenileme',
        userId: isStaff ? FakeBackend.staffId : FakeBackend.studentId,
        fullName: isStaff ? 'Demo Görevli' : 'Demo Öğrenci',
        role: isStaff ? UserRole.staff : UserRole.student,
      ),
    );
  }
}

/// Öğrencinin bildirimleri ve yeni bildirim. Yer tarifi yazılmadıysa yeni
/// bildirimin yeri "Yer tarifi yok" görünür.
class _FakeStudentReports implements ReportsSource, ReportCreator {
  _FakeStudentReports(this._demo);

  final FakeBackend _demo;

  @override
  Future<ReportsPageResult> fetchPage({
    required int offset,
    required int limit,
  }) async {
    final items = _demo._list((r) => r.reporterId == FakeBackend.studentId);
    return ReportsPageLoaded(items.skip(offset).take(limit).toList());
  }

  @override
  Future<ReportCreateResult> create(NewReport report) async {
    _demo
            ._add(
              FakeBackend.studentId,
              report.category,
              report.place ?? 'Yer tarifi yok',
              DateTime.now(),
            )
            .description =
        report.description;
    return const ReportCreated();
  }
}

/// Görevli listesi, üstlenme ve çözme; sunucudaki gibi üstlenilmiş bildirim
/// ikinci kez üstlenilemez (Rule 02), yalnızca üstlenen çözer (Rule 03) ve
/// çözülünce bildirimi açan öğrenciye "çözüldü" bildirimi düşer (Rule 04).
class _FakeStaffReports
    implements StaffReportsSource, ReportAssigner, ReportResolver {
  _FakeStaffReports(this._demo);

  final FakeBackend _demo;

  @override
  Future<ReportsPageResult> fetchPage(
    StaffReportsView view, {
    ReportCategory? category,
    required int offset,
    required int limit,
  }) async {
    bool inView(_FakeReport report) => switch (view) {
      StaffReportsView.incoming => report.status == ReportStatus.yeni,
      StaffReportsView.mine => report.assigneeId == FakeBackend.staffId,
    };
    final items = _demo._list(
      (r) => inView(r) && (category == null || r.category == category),
    );
    return ReportsPageLoaded(items.skip(offset).take(limit).toList());
  }

  @override
  Future<ReportAssignResult> assign(String reportId) async {
    final report = _demo._reports.where((r) => r.id == reportId).firstOrNull;
    if (report == null) return const ReportAssignFailed();
    if (report.assigneeId != null) return const ReportAlreadyTaken();
    report
      ..assigneeId = FakeBackend.staffId
      ..status = ReportStatus.ustlenildi
      ..history.add(
        StatusChange(to: ReportStatus.ustlenildi, changedAt: DateTime.now()),
      );
    return const ReportAssigned();
  }

  /// Demo gerçek sonuç fotoğrafını saklamaz; yerine örnek adres konur.
  @override
  Future<ReportResolveResult> resolve({
    required String reportId,
    required PickedPhoto photo,
    String? note,
  }) async {
    final report = _demo._reports.where((r) => r.id == reportId).firstOrNull;
    if (report == null) return const ReportResolveFailed();
    if (report.assigneeId != FakeBackend.staffId ||
        report.status != ReportStatus.ustlenildi) {
      return const ReportResolveRejected('Bu bildirimi siz üstlenmediniz.');
    }
    report
      ..status = ReportStatus.cozuldu
      ..resolution = Resolution(photoUrl: FakeBackend._photoUrl, note: note)
      ..history.add(
        StatusChange(to: ReportStatus.cozuldu, changedAt: DateTime.now()),
      );
    _demo._notifications.insert(
      0,
      NotificationItem(
        id: 'n${_demo._nextId++}',
        reportId: report.id,
        message: resolvedNotificationMessage,
        createdAt: DateTime.now(),
        isRead: false,
      ),
    );
    return const ReportResolved();
  }
}

class _FakeNotifications implements NotificationsSource {
  _FakeNotifications(this._demo);

  final FakeBackend _demo;

  @override
  Future<NotificationsResult> fetchFirstPage() async {
    final items = List.of(_demo._notifications);
    final unread = items.where((item) => !item.isRead).length;
    return NotificationsLoaded(items: items, unreadCount: unread);
  }

  @override
  Future<bool> markRead(String notificationId) async {
    final list = _demo._notifications;
    final index = list.indexWhere((item) => item.id == notificationId);
    if (index < 0) return false;
    list[index] = list[index].markedRead();
    return true;
  }
}

/// Kamera yerine her seferinde 1x1 piksellik sahte bir PNG verir.
class _FakePhotoPicker implements PhotoPicker {
  static final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      PhotoPicked(PickedPhoto(bytes: _png, contentType: 'image/png'));
}

class _FakeReportDetail implements ReportDetailSource {
  _FakeReportDetail(this._demo);

  final FakeBackend _demo;

  @override
  Future<ReportDetailResult> fetch(String reportId) async {
    final report = _demo._find(reportId);
    if (report == null) return const ReportDetailNotFound();
    return ReportDetailLoaded(report.toDetail());
  }
}

/// GPS yerine her seferinde örnek bir kampüs noktası verir (gerçek sınır değil).
class _FakeGps implements LocationProvider {
  @override
  Future<GpsResult> current() async =>
      const GpsFix(latitude: 36.5871, longitude: 36.1742);
}

/// Sahte bina listesi; gerçeği sunucudaki seed verisinden gelecek.
class _FakeBuildings implements BuildingsSource {
  @override
  Future<BuildingsResult> fetch() async => const BuildingsLoaded([
    Building(id: 'demo-a', name: 'A Blok'),
    Building(id: 'demo-b', name: 'B Blok'),
    Building(id: 'demo-k', name: 'Kütüphane'),
  ]);
}

/// Sahte veriyle kaynaklar; verilen [photoPicker], [gps] ve [auth] onun yerine
/// kullanılır.
MobilSources fakeSources(
  FakeBackend demo, {
  PhotoPicker? photoPicker,
  LocationProvider? gps,
}) => MobilSources(
  auth: demo.auth,
  myReports: demo.myReports,
  creator: demo.creator,
  staffReports: demo.staffReports,
  assigner: demo.assigner,
  notifications: demo.notifications,
  resolver: demo.resolver,
  photoPicker: photoPicker ?? demo.photoPicker,
  reportDetail: demo.reportDetail,
  gps: gps ?? demo.gps,
  buildings: demo.buildings,
);
