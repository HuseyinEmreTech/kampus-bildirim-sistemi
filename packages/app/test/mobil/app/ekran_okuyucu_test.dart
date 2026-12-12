import 'dart:convert';

import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/demo/demo_backend.dart';
import 'package:campus_app/mobil/demo/memory_session_store.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _tinyPng = PickedPhoto(
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
  contentType: 'image/png',
);

class _FixedPhotoPicker implements PhotoPicker {
  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      PhotoPicked(_tinyPng);
}

Future<void> _openCreateForm(WidgetTester tester) async {
  await tester.pumpWidget(
    MobilApp(
      auth: AuthController(MemorySessionStore()),
      sources: MobilSources.demo(
        DemoBackend(),
        photoPicker: _FixedPhotoPicker(),
      ),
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
  await tester.tap(find.byTooltip('Bildirim oluştur'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('selectedPhoto_hasScreenReaderLabel', (tester) async {
    // Arrange
    final semantics = tester.ensureSemantics();
    await _openCreateForm(tester);

    // Act
    await tester.ensureVisible(find.text('Fotoğraf çek'));
    await tester.tap(find.text('Fotoğraf çek'));
    await tester.pumpAndSettle();

    // Assert: seçilen fotoğraf ekran okuyucuda adıyla okunur.
    expect(find.bySemanticsLabel('Seçilen fotoğraf'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('screenReaderTexts_areTurkish', (tester) async {
    // Arrange
    final semantics = tester.ensureSemantics();

    // Act
    await _openCreateForm(tester);

    // Assert: Flutter'ın kendi metinleri (geri düğmesi, karakter sayacı)
    // İngilizce değil Türkçe okunur.
    expect(find.byTooltip('Geri'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('characters remaining')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('500 karakter')), findsOneWidget);
    semantics.dispose();
  });
}
