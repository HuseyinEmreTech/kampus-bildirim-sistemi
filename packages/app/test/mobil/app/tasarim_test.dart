import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/data/staff_reports_source.dart';
import 'package:campus_app/mobil/features/reports/presentation/staff/resolve_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/staff/staff_reports_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/widgets/report_card.dart';
import 'package:campus_app/mobil/features/reports/presentation/widgets/report_list_body.dart';
import 'package:campus_app/mobil/features/reports/presentation/widgets/status_pill.dart';
import 'package:campus_app/mobil/shared/ui/floating_nav_bar.dart';
import 'package:campus_app/mobil/shared/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';
import '../support/staff_fakes.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MobilApp(
      auth: AuthController(MemorySessionStore()),
      sources: fakeSources(FakeBackend()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester) async {
  await tester.ensureVisible(find.widgetWithText(TextFormField, 'E-posta'));
  await tester.enterText(
    find.widgetWithText(TextFormField, 'E-posta'),
    'ayse@ornek.edu',
  );
  await tester.ensureVisible(find.widgetWithText(TextFormField, 'Şifre'));
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.ensureVisible(find.text('Giriş yap'));
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

/// Görevli ekranlarını uygulamanın temasıyla açar.
Widget _themed(Widget home, {required bool dark}) =>
    MaterialApp(theme: dark ? buildDarkTheme() : buildLightTheme(), home: home);

StaffReportsScreen _staffScreen(ReportsPageResult incoming) =>
    StaffReportsScreen(
      source: FakeStaffReportsSource({
        StaffReportsView.incoming: [incoming],
      }),
      assigner: FakeReportAssigner(),
      resolver: UnusedResolver(),
      photoPicker: PngPicker(),
    );

ResolveScreen _resolveScreen() => ResolveScreen(
  reportId: 'r1',
  resolver: UnusedResolver(),
  photoPicker: PngPicker(),
);

/// Dar ekranda görünmeyen düğmeye önce kaydırıp sonra dokunur.
Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Yeni bildirim ekranını boş, hatalı ve dolu haliyle çizdirip geri döner.
Future<void> _visitCreateScreen(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Yeni bildirim'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);

  await _scrollAndTap(tester, find.text('Gönder'));
  expect(find.text('Kategori seçin'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await _scrollAndTap(tester, find.text('Bina listesinden seç'));
  expect(tester.takeException(), isNull);
  await _scrollAndTap(tester, find.text('Galeriden seç'));
  await _scrollAndTap(tester, find.text('Konumumu al'));
  expect(find.text('Konum alındı'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// Çözülmüş bildirimin detayını sonuna kadar kaydırıp geri döner.
Future<void> _visitDetailScreen(WidgetTester tester) async {
  await _scrollAndTap(tester, find.text('Kütüphane'));
  expect(find.text('Bildirim detayı'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.scrollUntilVisible(
    find.text('Durum geçmişi'),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  expect(tester.takeException(), isNull);

  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

ReportListItem _report(ReportStatus status) => ReportListItem(
  id: 'r1',
  category: ReportCategory.ariza,
  status: status,
  place: 'A Blok',
  createdAt: DateTime(2026, 10, 15),
);

void main() {
  testWidgets('ekranlar_dar_ekran_ve_buyuk_yazida_tasmaz', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    for (final brightness in [Brightness.light, Brightness.dark]) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await _pumpApp(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Kampüs Bildirim'), findsOneWidget);

      await _login(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(FloatingNavBar),
          matching: find.text('Sorunlarım'),
        ),
        findsOneWidget,
      );
      expect(find.text('Kampüs Bildirim'), findsNothing);

      await _visitCreateScreen(tester);
      await _visitDetailScreen(tester);
    }
  });

  testWidgets('kart_durum_seridi_durum_rengini_alir', (tester) async {
    for (final (status, color) in [
      (ReportStatus.yeni, campusSeedColor),
      (ReportStatus.ustlenildi, campusAmber),
      (ReportStatus.cozuldu, campusGreen),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReportCard(report: _report(status))),
        ),
      );

      final dot = find.descendant(
        of: find.byType(StatusPill),
        matching: find.byType(DecoratedBox),
      );
      expect(
        tester
            .widgetList<DecoratedBox>(dot)
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.color),
        contains(color),
      );
    }
  });

  testWidgets('liste_hata_durumunda_tekrar_dene_gosterir', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportListBody(
            isLoading: false,
            loadFailed: true,
            items: const [],
            emptyMessage: 'Henüz bildiriminiz yok',
            onRefresh: () async {},
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tekrar dene'));

    expect(retried, isTrue);
  });

  testWidgets('bos_liste_ipucu_yalniz_verilirse_gorunur', (tester) async {
    Future<void> pumpEmpty({String? hint}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportListBody(
            isLoading: false,
            loadFailed: false,
            items: const [],
            emptyMessage: 'Bildirim yok',
            emptyHint: hint,
            onRefresh: () async {},
            onRetry: () {},
          ),
        ),
      ),
    );

    await pumpEmpty();
    expect(find.text('Bildirim yok'), findsOneWidget);
    expect(find.textContaining('+ düğmesini'), findsNothing);

    await pumpEmpty(hint: 'Yeni bildirim eklemek için + düğmesini kullanın');
    expect(find.textContaining('+ düğmesini'), findsOneWidget);
  });

  group('görevli ekranları', () {
    testWidgets('ekranlar_dar_ekran_ve_buyuk_yazida_tasmaz', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      for (final dark in [false, true]) {
        for (final result in [
          ReportsPageLoaded([
            for (final status in ReportStatus.values) _report(status),
          ]),
          const ReportsPageLoaded([]),
          const ReportsPageFailed(),
        ]) {
          // Her durumda ekran sıfırdan kurulsun.
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpWidget(_themed(_staffScreen(result), dark: dark));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(_themed(_resolveScreen(), dark: dark));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Fotoğraf çek'));
        await tester.tap(find.text('Fotoğraf çek'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Çözüldü olarak işaretle'));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('gorevli_ekranlarinda_alanlar_baslikli', (tester) async {
      await tester.pumpWidget(
        _themed(_staffScreen(const ReportsPageLoaded([])), dark: false),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChoiceChip, 'Tümü'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_themed(_resolveScreen(), dark: false));
      await tester.pumpAndSettle();
      for (final title in ['Sonuç fotoğrafı', 'Çözüm notu']) {
        expect(find.widgetWithText(Card, title), findsOneWidget);
      }
    });
  });
}
