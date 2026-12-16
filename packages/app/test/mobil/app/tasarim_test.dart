import 'package:campus_app/mobil/features/reports/data/report_creator.dart';
import 'package:campus_app/mobil/features/reports/data/report_detail_source.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/data/reports_source.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/report_create_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/report_detail_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/reports_list_screen.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/widgets/report_card.dart';
import 'package:campus_app/mobil/shared/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/reports/student/report_create_test.dart' as olustur;
import '../features/reports/student/report_detail_test.dart' as detay;
import '../features/reports/student/reports_list_test.dart' as liste;

const _statusStripKey = Key('report-status-strip');

/// Kabul ölçütü: 360×640 ekran, 1.3 yazı ölçeği (eşiğin tam değeri).
const _narrowScreen = Size(360, 640);
const _textScale = 1.3;

const _longPlace = 'Mühendislik Fakültesi B Blok 2. kat koridoru';

Widget _narrowApp({required bool dark, required Widget home}) => MaterialApp(
  theme: dark ? buildDarkTheme() : buildLightTheme(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: const TextScaler.linear(_textScale)),
    child: child!,
  ),
  home: home,
);

ReportListItem _longReport(ReportStatus status) => ReportListItem(
  id: 'r-${status.name}',
  category: ReportCategory.ariza,
  status: status,
  place: _longPlace,
  createdAt: DateTime(2026, 10, 15),
);

ReportListItem _report(ReportStatus status) => ReportListItem(
  id: 'r1',
  category: ReportCategory.ariza,
  status: status,
  place: 'A Blok',
  createdAt: DateTime(2026, 10, 15),
);

void main() {
  testWidgets('kart_durum_seridi_durum_rengini_alir', (tester) async {
    for (final (status, color) in [
      (ReportStatus.yeni, Colors.blue),
      (ReportStatus.ustlenildi, Colors.orange),
      (ReportStatus.cozuldu, Colors.green),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReportCard(report: _report(status))),
        ),
      );

      expect(
        tester.widget<Container>(find.byKey(_statusStripKey)).color,
        color,
      );
    }
  });

  testWidgets('ekranlar_dar_ekran_ve_buyuk_yazida_tasmaz', (tester) async {
    tester.view.physicalSize = _narrowScreen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final dark in [false, true]) {
      final tema = dark ? 'koyu' : 'açık';

      // Kart, ekran yüksekliğiyle sınırlı bir yerde de sığmalı (en dar durum).
      for (final status in ReportStatus.values) {
        await tester.pumpWidget(
          _narrowApp(
            dark: dark,
            home: Scaffold(body: ReportCard(report: _longReport(status))),
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'kart ${status.name}, $tema tema',
        );
      }

      // Liste: üç durumlu kart, boş durum ve hata durumu.
      for (final (ad, sonuc) in [
        (
          'liste dolu',
          ReportsPageLoaded([
            for (final status in ReportStatus.values) _longReport(status),
          ]),
        ),
        ('liste boş', const ReportsPageLoaded([])),
        ('liste hata', const ReportsPageFailed()),
      ]) {
        await tester.pumpWidget(
          _narrowApp(
            dark: dark,
            home: ReportsListScreen(
              source: liste.FakeReportsSource([sonuc]),
              createSources: liste.createSources(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$ad, $tema tema');
      }

      // Detay: çözülmüş bildirim (sonuç kartı ve durum geçmişi dahil).
      await tester.pumpWidget(
        _narrowApp(
          dark: dark,
          home: ReportDetailScreen(
            reportId: 'r1',
            source: detay.FakeReportDetailSource([
              ReportDetailLoaded(detay.detail(resolved: true)),
            ]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'detay, $tema tema');

      // Yeni bildirim: boş form, sonra fotoğraf ve konum seçilmiş hali.
      await tester.pumpWidget(
        _narrowApp(
          dark: dark,
          home: ReportCreateScreen(
            sources: ReportCreateSources(
              creator: olustur.FakeReportCreator(const ReportCreated()),
              photoPicker: olustur.FakePicker(),
              gps: olustur.FakeGps(),
              buildings: olustur.FakeBuildings(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'oluştur, $tema tema');
      await tester.ensureVisible(find.text('Fotoğraf çek'));
      await tester.tap(find.text('Fotoğraf çek'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Konumumu al'));
      await tester.tap(find.text('Konumumu al'));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'oluştur (dolu), $tema tema',
      );
    }
  });
}
