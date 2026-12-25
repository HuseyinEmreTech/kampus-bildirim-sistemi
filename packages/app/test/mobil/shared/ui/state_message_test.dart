import 'package:campus_app/mobil/shared/ui/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('stateMessage_showsIconTitleHintAndAction', (tester) async {
    await tester.pumpWidget(
      _host(
        const StateMessage(
          icon: Icons.inbox_rounded,
          title: 'Henüz bildirim yok',
          hint: 'Bildiriminiz çözülünce burada görürsünüz.',
          action: Text('Düğme'),
        ),
      ),
    );

    expect(find.byIcon(Icons.inbox_rounded), findsOneWidget);
    expect(find.text('Henüz bildirim yok'), findsOneWidget);
    expect(
      find.text('Bildiriminiz çözülünce burada görürsünüz.'),
      findsOneWidget,
    );
    expect(find.text('Düğme'), findsOneWidget);
  });

  testWidgets('stateMessage_hidesHintAndAction_whenNotGiven', (tester) async {
    await tester.pumpWidget(
      _host(
        const StateMessage(
          icon: Icons.done_all_rounded,
          title: 'Okunmamış bildirim yok',
        ),
      ),
    );

    expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
    expect(find.text('Okunmamış bildirim yok'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('stateMessage_usesGivenPadding', (tester) async {
    const padding = EdgeInsets.fromLTRB(32, 56, 32, 0);
    await tester.pumpWidget(
      _host(
        const StateMessage(
          icon: Icons.error_outline_rounded,
          title: 'Bildirimler yüklenemedi',
          padding: padding,
        ),
      ),
    );

    final paddingWidget = tester.widget<Padding>(
      find
          .ancestor(
            of: find.byIcon(Icons.error_outline_rounded),
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(paddingWidget.padding, padding);
  });
}
