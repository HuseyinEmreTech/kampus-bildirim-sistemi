import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/demo/demo_backend.dart';
import 'package:campus_app/mobil/demo/memory_session_store.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/ortak/features/reports/presentation/report_card.dart';
import 'package:campus_app/ortak/features/reports/presentation/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Telefondaki "en büyük yazı" ayarına yakın büyütme.
const _largestTextScale = 2.0;

/// Telefon boyutunda (360x780) ekranda, büyük yazıyla uygulamayı açar.
Future<void> _pumpLargeTextApp(WidgetTester tester) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(1080, 2340);
  tester.platformDispatcher.textScaleFactorTestValue = _largestTextScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MobilApp(
      auth: AuthController(MemorySessionStore()),
      sources: MobilSources.demo(DemoBackend()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'E-posta'),
    'ayse@ornek.edu',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

/// [text] kaç satırda çizildi (kelime ortadan bölünürse satır sayısı artar).
int _lineCount(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

/// [text] içindeki son satır (tarih) kaç satıra yayılarak çizildi.
int _lastLineRowCount(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final plain = paragraph.text.toPlainText();
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: plain.lastIndexOf('\n') + 1,
      extentOffset: plain.length,
    ),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

void main() {
  testWidgets('largeText_keepsCategoryNamesWhole', (tester) async {
    // Arrange
    await _pumpLargeTextApp(tester);

    // Act
    await tester.tap(find.byTooltip('Bildirim oluştur'));
    await tester.pumpAndSettle();

    // Assert: her kategori adı tek satırda, ortadan bölünmeden.
    for (final name in ['Arıza', 'Temizlik', 'Güvenlik', 'Diğer']) {
      expect(_lineCount(tester, find.text(name)), 1, reason: name);
    }
  });

  testWidgets('largeText_keepsCardPlaceAndDateWhole', (tester) async {
    // Arrange / Act
    await _pumpLargeTextApp(tester);

    // Assert: tarih tek satırda (ortadan bölünmüyor), durum etiketi kartta.
    final card = find.byType(ReportCard).first;
    final details = find.descendant(
      of: card,
      matching: find.textContaining('\n'),
    );
    expect(_lastLineRowCount(tester, details), 1);
    expect(
      find.descendant(of: card, matching: find.byType(StatusBadge)),
      findsOneWidget,
    );
  });
}
