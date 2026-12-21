import 'package:campus_app/mobil/shared/ui/breathing.dart';
import 'package:campus_app/mobil/shared/ui/buttons.dart';
import 'package:campus_app/mobil/shared/ui/motion.dart';
import 'package:campus_app/mobil/shared/ui/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {bool disableAnimations = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('primaryButton_callsOnPressed_whenTapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(PrimaryButton(label: 'Gönder', onPressed: () => taps++)),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Gönder'));

    expect(taps, 1);
  });

  testWidgets('primaryButton_showsSpinnerAndIgnoresTaps_whenLoading', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        PrimaryButton(
          label: 'Gönderiliyor…',
          onPressed: () => taps++,
          isLoading: true,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('primaryButton_showsIconBesideLabel_whenIconGivenAndIdle', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(PrimaryButton(label: 'Gönder', icon: Icons.send, onPressed: () {})),
    );

    expect(find.byIcon(Icons.send), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('primaryButton_spinnerReplacesIcon_whenLoading', (tester) async {
    await tester.pumpWidget(
      _host(
        PrimaryButton(
          label: 'Gönder',
          icon: Icons.send,
          onPressed: () {},
          isLoading: true,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.send), findsNothing);
  });

  testWidgets('primaryButton_showsOnlyLabel_whenNoIconAndIdle', (tester) async {
    await tester.pumpWidget(
      _host(PrimaryButton(label: 'Gönder', onPressed: () {})),
    );

    expect(find.text('Gönder'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('primaryButton_isDisabled_whenOnPressedNull', (tester) async {
    await tester.pumpWidget(
      _host(const PrimaryButton(label: 'Gönder', onPressed: null)),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('softButton_dangerUsesErrorColor', (tester) async {
    await tester.pumpWidget(
      _host(SoftButton(label: 'Çıkış yap', onPressed: () {}, danger: true)),
    );

    final text = tester.widget<Text>(find.text('Çıkış yap'));
    final scheme = Theme.of(tester.element(find.text('Çıkış yap'))).colorScheme;
    final style = tester
        .widget<FilledButton>(find.byType(FilledButton))
        .style!
        .foregroundColor!
        .resolve({});
    expect(text.data, 'Çıkış yap');
    expect(style, scheme.error);
  });

  testWidgets('fadeSlideIn_becomesFullyVisible_afterAnimation', (tester) async {
    await tester.pumpWidget(_host(const FadeSlideIn(child: Text('Merhaba'))));
    await tester.pumpAndSettle();

    final opacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.text('Merhaba'), matching: find.byType(Opacity))
          .first,
    );
    expect(opacity.opacity, 1);
  });

  testWidgets('fadeSlideIn_showsChildAtOnce_whenAnimationsDisabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const FadeSlideIn(child: Text('Merhaba')), disableAnimations: true),
    );

    expect(
      find.ancestor(of: find.text('Merhaba'), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('shake_doesNotMoveChild_untilTriggerChanges', (tester) async {
    await tester.pumpWidget(
      _host(const Shake(trigger: 0, child: Text('Hata'))),
    );
    final before = tester.getTopLeft(find.text('Hata'));
    await tester.pumpWidget(
      _host(const Shake(trigger: 1, child: Text('Hata'))),
    );
    await tester.pump(const Duration(milliseconds: 60));

    expect(tester.getTopLeft(find.text('Hata')), isNot(before));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Hata')), before);
  });

  testWidgets('skeletonList_hasNoRunningAnimation_whenDisabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const SkeletonList(), disableAnimations: true),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SkeletonCard), findsNWidgets(4));
  });

  testWidgets('breathingIcon_staysStill_whenDisabled', (tester) async {
    await tester.pumpWidget(
      _host(
        const BreathingIcon(icon: Icons.inbox_outlined),
        disableAnimations: true,
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
  });
}
