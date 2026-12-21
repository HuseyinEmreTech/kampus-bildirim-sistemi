import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/features/auth/presentation/login_screen.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/features/notifications/presentation/notifications_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/staff/resolve_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/staff/staff_reports_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/report_detail_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/reports_list_screen.dart';
import 'package:campus_app/mobil/shared/location/location_source.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MobilApp(
      auth: AuthController(MemorySessionStore()),
      sources: fakeSources(FakeBackend()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester, String email) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'E-posta'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('showsLogin_whenLoggedOut', (tester) async {
    await pumpApp(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('studentLogin_showsMyReportsThenNotifications', (tester) async {
    await pumpApp(tester);

    await login(tester, 'ayse@ornek.edu');
    expect(find.byType(ReportsListScreen), findsOneWidget);

    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets('shell_opensStaffHome_forStaffRole', (tester) async {
    await pumpApp(tester);

    await login(tester, 'gorevli@ornek.edu');

    expect(find.byType(StaffReportsScreen), findsOneWidget);
  });

  testWidgets('shell_hidesStaffScreens_forStudentRole', (tester) async {
    // Arrange
    await pumpApp(tester);

    // Act
    await login(tester, 'ayse@ornek.edu');

    // Assert: öğrenci görevli listesini ve Üstlen/Çöz düğmelerini görmez.
    expect(find.byType(StaffReportsScreen), findsNothing);
    expect(find.text('Gelen'), findsNothing);
    expect(find.text('Üstlen'), findsNothing);
  });

  testWidgets('shell_hidesStudentScreens_forStaffRole', (tester) async {
    // Arrange
    await pumpApp(tester);

    // Act
    await login(tester, 'gorevli@ornek.edu');

    // Assert: görevli öğrenci listesini ve oluşturma düğmesini görmez.
    expect(find.byType(ReportsListScreen), findsNothing);
    expect(find.byTooltip('Yeni bildirim'), findsNothing);
  });

  testWidgets('signOut_returnsToLogin', (tester) async {
    await pumpApp(tester);
    await login(tester, 'ayse@ornek.edu');

    await tester.tap(find.text('Çıkış'));
    await tester.pumpAndSettle();
    // Onay penceresi.
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('staffAssignsAndResolves_thenStudentIsNotified', (tester) async {
    await pumpApp(tester);
    await login(tester, 'gorevli@ornek.edu');

    // Öğrencinin B Blok bildirimini kartındaki düğmeyle üstlen.
    final bBlokCard = find.ancestor(
      of: find.textContaining('B Blok 2. kat'),
      matching: find.byType(Card),
    );
    // Üstlen düğmesi alt menünün arkasında kalmasın diye liste kaydırılır.
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: bBlokCard, matching: find.text('Üstlen')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Benimkiler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çöz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğraf çek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çözüldü olarak işaretle'));
    await tester.pumpAndSettle();
    expect(find.byType(ResolveScreen), findsNothing);

    await tester.tap(find.text('Çıkış'));
    await tester.pumpAndSettle();
    // Onay penceresi.
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await login(tester, 'ogrenci@ornek.edu');
    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();

    // Sahte verideki eski çözüm bildirimine bir yenisi eklenir.
    expect(find.text(resolvedNotificationMessage), findsNWidgets(2));
  });

  testWidgets('studentReportTap_opensDetail', (tester) async {
    await pumpApp(tester);
    await login(tester, 'ogrenci@ornek.edu');

    await tester.tap(find.textContaining('Kütüphane'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportDetailScreen), findsOneWidget);
    expect(find.text('Sonuç'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Bildiriminiz çözüldü'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsOneWidget);
  });

  testWidgets('staffReportTap_opensDetail', (tester) async {
    await pumpApp(tester);
    await login(tester, 'gorevli@ornek.edu');

    await tester.tap(find.textContaining('B Blok 2. kat'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsOneWidget);
  });

  testWidgets('studentCreatesReport_withPhotoAndLocation', (tester) async {
    await pumpApp(tester);
    await login(tester, 'ogrenci@ornek.edu');

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Temizlik'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Açıklama'),
      'Kantin masaları kirli',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Yer tarifi'),
      'Kantin',
    );
    for (final button in ['Fotoğraf çek', 'Konumumu al', 'Gönder']) {
      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('Kantin'), findsOneWidget);
  });

  test('fakeSources_useGivenPhotoPickerAndGps', () {
    final picker = _NoPhotoPicker();
    final gps = _NoGps();

    final sources = fakeSources(FakeBackend(), photoPicker: picker, gps: gps);

    expect(sources.photoPicker, same(picker));
    expect(sources.gps, same(gps));
    final demo = fakeSources(FakeBackend());
    expect(demo.photoPicker, isNot(same(picker)));
    expect(demo.gps, isNot(same(gps)));
  });

  testWidgets('studentDetail_hasNoStaffActions', (tester) async {
    await pumpApp(tester);
    await login(tester, 'ogrenci@ornek.edu');

    await tester.tap(find.textContaining('B Blok 2. kat'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Üstlen'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Çöz'), findsNothing);
  });

  testWidgets('staffReportTap_opensDetailWithActions', (tester) async {
    await pumpApp(tester);
    await login(tester, 'gorevli@ornek.edu');

    await tester.tap(find.textContaining('B Blok 2. kat'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportDetailScreen), findsOneWidget);

    final assign = find.descendant(
      of: find.byType(ReportDetailScreen),
      matching: find.widgetWithText(FilledButton, 'Üstlen'),
    );
    await tester.ensureVisible(assign);
    await tester.tap(assign);
    await tester.pumpAndSettle();

    expect(find.text('Bildirim üstlenildi'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReportDetailScreen),
        matching: find.widgetWithText(FilledButton, 'Çöz'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('staffDetailAssign_removesReportFromIncomingOnReturn', (
    tester,
  ) async {
    await pumpApp(tester);
    await login(tester, 'gorevli@ornek.edu');
    await tester.tap(find.textContaining('B Blok 2. kat'));
    await tester.pumpAndSettle();
    final assign = find.descendant(
      of: find.byType(ReportDetailScreen),
      matching: find.widgetWithText(FilledButton, 'Üstlen'),
    );
    await tester.ensureVisible(assign);
    await tester.tap(assign);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsNothing);
    expect(find.textContaining('B Blok 2. kat'), findsNothing);
  });
}

/// Gerçek kameranın yerine geçen boş seçici (yalnızca kimliği karşılaştırılır).
class _NoPhotoPicker implements PhotoPicker {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      const PhotoPickCancelled();
}

/// Gerçek GPS'in yerine geçen boş sağlayıcı (yalnızca kimliği karşılaştırılır).
class _NoGps implements LocationProvider {
  @override
  Future<GpsResult> current() async => const GpsUnavailable();
}
