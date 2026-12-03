import 'dart:convert';

import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/demo/demo_backend.dart';
import 'package:campus_app/mobil/demo/memory_session_store.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gerçek telefonda bulunanlar (#238, tur 1). Ekran Galaxy A56'ya yakın:
/// 384 x 832, altta 48 birimlik sistem gezinme tuşları.
const _screen = Size(384, 832);
const _navigationBar = 48.0;

/// Formun kaydırılması gereken kısa ekran.
const _shortScreen = Size(384, 480);

final _tinyPng = PickedPhoto(
  bytes: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
  contentType: 'image/png',
);

/// Android'in kapattığı uygulamadan bir fotoğraf bekleten seçici; bekleyen
/// fotoğraf bir kez okununca silinir (`image_picker` gibi).
class _PendingPhotoPicker implements PhotoPicker, LostPhotoRecovery {
  _PendingPhotoPicker([this.pending]);

  PickedPhoto? pending;

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      PhotoPicked(_tinyPng);

  @override
  Future<PickedPhoto?> recoverLostPhoto() async {
    final photo = pending;
    pending = null;
    return photo;
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  PhotoPicker? picker,
  double textScale = 1,
  Size screen = _screen,
}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _navigationBar);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MobilApp(
      auth: AuthController(MemorySessionStore()),
      sources: MobilSources.demo(DemoBackend(), photoPicker: picker),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester, String email) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'E-posta'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await _tap(tester, find.text('Giriş yap'));
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(
    find.byType(SingleChildScrollView).last,
    const Offset(0, -3000),
  );
  await tester.pumpAndSettle();
}

/// [text] tek satırda mı çizildi (kelime ortadan bölünmedi mi).
bool _onOneLine(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: 0,
      extentOffset: paragraph.text.toPlainText().length,
    ),
  );
  return boxes.map((box) => box.top.round()).toSet().length == 1;
}

void main() {
  testWidgets('submitButton_staysAboveNavigationBar', (tester) async {
    // Arrange
    await _pumpApp(tester, screen: _shortScreen);
    await _login(tester, 'ogrenci@ornek.edu');
    await _tap(tester, find.byTooltip('Bildirim oluştur'));

    // Act
    await _scrollToEnd(tester);

    // Assert
    expect(
      tester.getBottomLeft(find.byType(FilledButton)).dy,
      lessThanOrEqualTo(_shortScreen.height - _navigationBar),
    );
  });

  testWidgets('resolveButton_staysAboveNavigationBar', (tester) async {
    // Arrange
    await _pumpApp(tester, screen: _shortScreen);
    await _login(tester, 'gorevli@ornek.edu');
    await _tap(tester, find.text('Üstlen').first);
    await _tap(tester, find.text('Benimkiler'));
    await _tap(tester, find.text('Çöz').first);
    await _tap(tester, find.text('Fotoğraf çek'));

    // Act
    await _scrollToEnd(tester);

    // Assert
    expect(
      tester.getBottomLeft(find.byType(FilledButton).last).dy,
      lessThanOrEqualTo(_shortScreen.height - _navigationBar),
    );
  });
}
