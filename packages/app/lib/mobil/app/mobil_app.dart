import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;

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
import '../shared/ui/floating_nav_bar.dart';

/// Ekranların kullandığı kaynaklar: uygulamada sunucu, testlerde sahte veri.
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

/// [apiUrl] boşsa `null`. Doluysa o adresteki sunucu: istemci belirteci
/// oturumdan okur, 401'de bir kez yeniler, olmazsa çıkış yapar.
MobilSetup? mobilSetup({
  required String apiUrl,
  required SessionStore store,
  required PhotoPicker photoPicker,
  required LocationProvider gps,
  http.Client? client,
}) {
  if (apiUrl.isEmpty) return null;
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
      // Durum çubuğu simgeleri zemine göre koyu ya da açık olur; giriş ekranı
      // (mavi zemin) kendi açık simgelerini ayrıca verir.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: child!,
      ),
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
            'Sorunlarım',
            Icons.list_alt_rounded,
            ReportsListScreen(
              source: sources.myReports,
              greetingName: auth.session?.fullName,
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
            Icons.assignment_rounded,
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

/// Rolün sayfaları yüzen alt menüde; menünün sonunda "Çıkış" (sayfa değil,
/// onay penceresi açar).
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
  /// Okunmamış bildirim sayısı; menü rozeti onu gösterir.
  final _unread = ValueNotifier<int>(0);
  final _opened = <int>{0};
  int _index = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadUnreadCount());
  }

  @override
  void dispose() {
    _unread.dispose();
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    final source = widget.notificationSource;
    if (source == null) return;
    final result = await source.fetchFirstPage();
    if (!mounted) return;
    switch (result) {
      case NotificationsLoaded(:final unreadCount):
        _unread.value = unreadCount;
      case NotificationsFailed():
        break;
    }
  }

  void _openNotification(NotificationItem item) {
    final detail = widget.onNotificationTap?.call(item.reportId);
    if (detail != null) unawaited(detail);
  }

  List<(String label, IconData icon, Widget page)> _buildPages() {
    final source = widget.notificationSource;
    if (source == null) return widget.pages;
    return [
      ...widget.pages,
      (
        'Bildirimler',
        Icons.notifications_rounded,
        NotificationsScreen(
          source: source,
          onNotificationTap: _openNotification,
          onUnreadCountChanged: (count) => _unread.value = count,
        ),
      ),
    ];
  }

  Future<void> _confirmSignOut() async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkmak istediğinize emin misiniz?'),
        content: const Text(
          'Çıkınca bir sonraki girişte e-posta ve şifrenizi yeniden '
          'yazmanız gerekir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) widget.onSignOut();
  }

  void _select(int index, int pageCount) {
    // Son düğme "Çıkış"; sayfa değil.
    if (index == pageCount) {
      unawaited(_confirmSignOut());
      return;
    }
    // Önceki sekmenin mesajı yeni sekmedeki düğmeleri örtmesin.
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _index = index;
      _opened.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    final notificationIndex = widget.notificationSource == null
        ? -1
        : pages.length - 1;
    return Scaffold(
      // Sayfalar menünün arkasına uzanır; cam etkisi içeriği bulanıklaştırır.
      extendBody: true,
      body: Stack(
        children: [
          for (final (index, page) in pages.indexed)
            // Bildirim sayfası baştan kurulur ki menü rozeti hemen görünsün.
            if (_opened.contains(index) || index == notificationIndex)
              Offstage(
                offstage: index != _index,
                child: TickerMode(
                  enabled: index == _index,
                  child: _PageFade(active: index == _index, child: page.$3),
                ),
              ),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: _index,
        onSelected: (index) => _select(index, pages.length),
        tabs: [
          for (final (index, page) in pages.indexed)
            NavTab(
              label: page.$1,
              icon: page.$2,
              badge: index == notificationIndex ? _unread : null,
            ),
          const NavTab(label: 'Çıkış', icon: Icons.logout_rounded),
        ],
      ),
    );
  }
}

/// Sayfa görünür olduğunda (ilk açılış ya da sekme değişimi) solarak belirir.
class _PageFade extends StatefulWidget {
  const _PageFade({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_PageFade> createState() => _PageFadeState();
}

class _PageFadeState extends State<_PageFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: switchDuration,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(_PageFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: widget.child,
    );
  }
}
