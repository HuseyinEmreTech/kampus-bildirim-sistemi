import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;

import '../demo/demo_backend.dart';
import '../features/auth/data/auth_source.dart';
import '../features/auth/data/http_auth_source.dart';
import '../features/auth/data/session.dart';
import '../features/auth/data/session_store.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/state/auth_controller.dart';
import '../features/notifications/data/http_notifications_source.dart';
import '../features/notifications/data/notification_item.dart';
import '../features/notifications/data/notifications_source.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/reports/data/http_report_actions.dart';
import '../features/reports/data/http_report_creator.dart';
import '../features/reports/data/http_report_detail_source.dart';
import '../features/reports/data/http_reports_source.dart';
import '../features/reports/data/report_assigner.dart';
import '../features/reports/data/report_creator.dart';
import '../features/reports/data/report_detail.dart';
import '../features/reports/data/report_detail_source.dart';
import '../features/reports/data/report_resolver.dart';
import '../features/reports/data/report_list_item.dart';
import '../features/reports/data/reports_source.dart';
import '../features/reports/data/staff_reports_source.dart';
import '../features/reports/presentation/staff/staff_report_actions.dart';
import '../features/reports/presentation/staff/staff_reports_screen.dart';
import '../features/reports/presentation/student/report_create_screen.dart';
import '../features/reports/presentation/student/report_detail_screen.dart';
import '../features/reports/presentation/student/reports_list_screen.dart';
import '../shared/api/api_client.dart';
import '../shared/app_theme.dart';
import '../shared/location/http_buildings_source.dart';
import '../shared/location/location_source.dart';
import '../shared/photo/photo_picker.dart';

/// Ekranların kullandığı kaynaklar: demo ya da sunucu ([MobilSources.http]).
class MobilSources {
  const MobilSources({
    required this.auth,
    required this.myReports,
    required this.creator,
    required this.staffReports,
    required this.assigner,
    required this.notifications,
    required this.resolver,
    required this.photoPicker,
    required this.reportDetail,
    required this.gps,
    required this.buildings,
  });

  /// Demo verisi; [photoPicker] ve [gps] verilirse demo yerine onlar
  /// (telefonda gerçek kamera ve GPS).
  MobilSources.demo(
    DemoBackend demo, {
    PhotoPicker? photoPicker,
    LocationProvider? gps,
  }) : this(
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

  /// Sunucudaki uçlar; hepsi aynı [api] istemcisini (belirteç, yenileme)
  /// kullanır. Fotoğraf ve konum telefondan gelir.
  MobilSources.http(
    ApiClient api, {
    required PhotoPicker photoPicker,
    required LocationProvider gps,
  }) : this(
         auth: HttpAuthSource(api),
         myReports: HttpReportsSource(api),
         creator: HttpReportCreator(api),
         staffReports: HttpStaffReportsSource(api),
         assigner: HttpReportAssigner(api),
         notifications: HttpNotificationsSource(api),
         resolver: HttpReportResolver(api),
         photoPicker: photoPicker,
         reportDetail: HttpReportDetailSource(api),
         gps: gps,
         buildings: HttpBuildingsSource(api),
       );

  final AuthSource auth;
  final ReportsSource myReports;
  final ReportCreator creator;
  final StaffReportsSource staffReports;
  final ReportAssigner assigner;
  final NotificationsSource notifications;
  final ReportResolver resolver;
  final PhotoPicker photoPicker;
  final ReportDetailSource reportDetail;
  final LocationProvider gps;
  final BuildingsSource buildings;
}

/// Uygulamanın oturumu ve kaynakları.
typedef MobilSetup = ({AuthController auth, MobilSources sources});

/// [apiUrl] boşsa demo; doluysa o adresteki sunucu. Sunucu modunda istemci
/// belirteci oturumdan okur, 401'de bir kez yeniler, olmazsa çıkış yapar.
MobilSetup mobilSetup({
  required String apiUrl,
  required SessionStore store,
  required PhotoPicker photoPicker,
  required LocationProvider gps,
  http.Client? client,
}) {
  if (apiUrl.isEmpty) {
    return (
      auth: AuthController(store),
      sources: MobilSources.demo(
        DemoBackend(),
        photoPicker: photoPicker,
        gps: gps,
      ),
    );
  }
  late final AuthController auth;
  final api = ApiClient(
    baseUrl: Uri.parse(apiUrl),
    client: client,
    token: () => auth.session?.accessToken,
    refresh: () => auth.refresh(),
    onUnauthorized: () => unawaited(auth.signOut()),
  );
  auth = AuthController(store, api: api);
  return (
    auth: auth,
    sources: MobilSources.http(api, photoPicker: photoPicker, gps: gps),
  );
}

/// Mobil uygulamanın kökü: tema; giriş yapılmadıysa giriş ekranı, yapıldıysa
/// role göre ana ekran (USR 07).
class MobilApp extends StatelessWidget {
  const MobilApp({super.key, required this.auth, required this.sources});

  final AuthController auth;
  final MobilSources sources;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Bildirim',
      // Flutter'ın kendi metinleri (geri düğmesi, karakter sayacı, ekran
      // okuyucu ipuçları) Türkçe.
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      home: ListenableBuilder(
        listenable: auth,
        builder: (context, _) => _buildHome(context),
      ),
    );
  }

  /// Kamera açıkken uygulama kapandıysa bekleyen fotoğraf, yeni giriş
  /// yapılırken okunup atılır: önceki hesabın fotoğrafı sonraki hesabın
  /// formuna gelmesin. Açılışta kayıtlı oturum geri yüklenince giriş ekranı
  /// açılmadığından aynı hesabın fotoğrafı yerinde kalır.
  void _discardLostPhoto() {
    if (sources.photoPicker case final LostPhotoRecovery recovery) {
      unawaited(recovery.recoverLostPhoto());
    }
  }

  Widget _buildHome(BuildContext context) {
    void signOut() => unawaited(auth.signOut());
    // Görevli detayda Üstlen / Çöz de görür; öğrenci yalnızca bilgileri.
    Future<void> openDetail(String reportId, {ReportActionBuilder? actions}) =>
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReportDetailScreen(
              reportId: reportId,
              source: sources.reportDetail,
              actionBuilder: actions,
            ),
          ),
        );
    Widget staffActions(ReportDetail detail, Future<void> Function() reload) =>
        StaffReportActions(
          detail: detail,
          assigner: sources.assigner,
          resolver: sources.resolver,
          photoPicker: sources.photoPicker,
          onChanged: reload,
        );
    // Kimliği olmayan kartta dokunma bir şey yapmaz.
    Future<void> openReport(
      ReportListItem report, {
      ReportActionBuilder? actions,
    }) async {
      final reportId = report.id;
      if (reportId != null) await openDetail(reportId, actions: actions);
    }

    return switch (auth.session?.role) {
      null => LoginScreen(
        source: sources.auth,
        onLoggedIn: (session) {
          _discardLostPhoto();
          unawaited(auth.signIn(session));
        },
      ),
      UserRole.student => _RoleHome(
        onSignOut: signOut,
        pages: [
          (
            'Bildirimlerim',
            Icons.list_alt,
            ReportsListScreen(
              source: sources.myReports,
              createSources: ReportCreateSources(
                creator: sources.creator,
                photoPicker: sources.photoPicker,
                gps: sources.gps,
                buildings: sources.buildings,
              ),
              onReportTap: openReport,
            ),
          ),
        ],
        notificationSource: sources.notifications,
        onNotificationTap: openDetail,
      ),
      UserRole.staff => _RoleHome(
        onSignOut: signOut,
        pages: [
          (
            'Bildirimler',
            Icons.assignment,
            StaffReportsScreen(
              source: sources.staffReports,
              assigner: sources.assigner,
              resolver: sources.resolver,
              photoPicker: sources.photoPicker,
              onReportTap: (report) =>
                  openReport(report, actions: staffActions),
            ),
          ),
        ],
      ),
    };
  }
}

/// Rolün sayfaları alt menüde; menünün sonunda "Çıkış".
class _RoleHome extends StatefulWidget {
  const _RoleHome({
    required this.pages,
    required this.onSignOut,
    this.notificationSource,
    this.onNotificationTap,
  });

  final List<(String label, IconData icon, Widget page)> pages;
  final VoidCallback onSignOut;
  final NotificationsSource? notificationSource;
  final Future<void> Function(String reportId)? onNotificationTap;

  @override
  State<_RoleHome> createState() => _RoleHomeState();
}

class _RoleHomeState extends State<_RoleHome> {
  int _index = 0;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadUnreadCount());
  }

  Future<void> _loadUnreadCount() async {
    final source = widget.notificationSource;
    if (source == null) return;
    final result = await source.fetchFirstPage();
    if (!mounted) return;
    switch (result) {
      case NotificationsLoaded(:final unreadCount):
        setState(() => _unreadCount = unreadCount);
      case NotificationsFailed():
        break;
    }
  }

  Future<void> _openNotification(NotificationItem item) async {
    final source = widget.notificationSource;
    if (source == null) return;
    final detail = widget.onNotificationTap?.call(item.reportId);
    if (detail != null) unawaited(detail);
    final marked = await source.markRead(item.id);
    if (!mounted || !marked) return;
    setState(() {
      _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
    });
  }

  List<(String label, IconData icon, Widget page)> _buildPages() {
    final source = widget.notificationSource;
    if (source == null) return widget.pages;
    return [
      ...widget.pages,
      (
        'Bildirimler',
        Icons.notifications,
        NotificationsScreen(
          source: source,
          onNotificationTap: (item) => unawaited(_openNotification(item)),
        ),
      ),
    ];
  }

  void _select(int index) {
    final pages = _buildPages();
    // Son düğme "Çıkış"; sayfa değil.
    if (index == pages.length) return widget.onSignOut();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    return Scaffold(
      body: pages[_index].$3,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final (label, icon, _) in pages)
            NavigationDestination(
              icon: label == 'Bildirimler'
                  ? Badge(
                      isLabelVisible: _unreadCount > 0,
                      label: Text('$_unreadCount'),
                      child: Icon(icon),
                    )
                  : Icon(icon),
              label: label,
            ),
          const NavigationDestination(icon: Icon(Icons.logout), label: 'Çıkış'),
        ],
      ),
    );
  }
}
