import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';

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

void main() {
  testWidgets('ekranlar_dar_ekran_ve_buyuk_yazida_tasmaz', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _pumpApp(tester);
    expect(find.text('Kampüs Bildirim'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _login(tester);
    expect(tester.takeException(), isNull);
  });
}
