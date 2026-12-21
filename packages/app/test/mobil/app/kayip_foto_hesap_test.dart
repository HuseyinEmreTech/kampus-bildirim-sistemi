import 'dart:typed_data';

import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/shared/photo/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';

const _recoveredMessage = 'Önceki çekimden kalan fotoğraf eklendi';

/// Android'in kapattığı uygulamadan bir fotoğraf bekleten seçici; bekleyen
/// fotoğraf bir kez okununca silinir (`image_picker` gibi).
class _PendingPhotoPicker implements PhotoPicker, LostPhotoRecovery {
  PickedPhoto? pending;

  @override
  Future<PhotoPickResult> pick(PhotoSource source) async =>
      const PhotoPickCancelled();

  @override
  Future<PickedPhoto?> recoverLostPhoto() async {
    final photo = pending;
    pending = null;
    return photo;
  }
}

final _photo = PickedPhoto(
  bytes: Uint8List.fromList([1, 2, 3]),
  contentType: 'image/png',
);

Future<void> _login(WidgetTester tester, String email) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'E-posta'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lostPhoto_isNotOfferedToNextAccount', (tester) async {
    // Arrange: görevli girişteyken kaybolan bir fotoğraf bekliyor.
    final picker = _PendingPhotoPicker();
    await tester.pumpWidget(
      MobilApp(
        auth: AuthController(MemorySessionStore()),
        sources: fakeSources(FakeBackend(), photoPicker: picker),
      ),
    );
    await tester.pumpAndSettle();
    await _login(tester, 'gorevli@ornek.edu');
    picker.pending = _photo;

    // Act: görevli çıkar, öğrenci girip yeni bildirim açar.
    await tester.tap(find.text('Çıkış'));
    await tester.pumpAndSettle();
    // Onay penceresi.
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await _login(tester, 'ayse@ornek.edu');
    await tester.tap(find.byTooltip('Yeni bildirim'));
    await tester.pumpAndSettle();

    // Assert: başka hesabın fotoğrafı forma gelmez.
    expect(find.text(_recoveredMessage), findsNothing);
  });

  testWidgets('lostPhoto_stillReturnsToSameSession', (tester) async {
    // Arrange: öğrenci girişteyken kaybolan fotoğraf bekliyor.
    final picker = _PendingPhotoPicker();
    await tester.pumpWidget(
      MobilApp(
        auth: AuthController(MemorySessionStore()),
        sources: fakeSources(FakeBackend(), photoPicker: picker),
      ),
    );
    await tester.pumpAndSettle();
    await _login(tester, 'ayse@ornek.edu');
    picker.pending = _photo;

    // Act
    await tester.tap(find.byTooltip('Yeni bildirim'));
    await tester.pumpAndSettle();

    // Assert: aynı oturumda fotoğraf geri gelir.
    expect(find.text(_recoveredMessage), findsOneWidget);
  });
}
