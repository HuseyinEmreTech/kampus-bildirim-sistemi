import 'package:campus_app/mobil/shared/ui/sliding_segments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

enum _View { a, b }

Future<void> _pump(
  WidgetTester tester, {
  required _View value,
  required ValueChanged<_View> onChanged,
  Map<_View, int> counts = const {},
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SlidingSegments<_View>(
          value: value,
          onChanged: onChanged,
          segments: [
            Segment(_View.a, 'Gelen', count: counts[_View.a]),
            Segment(_View.b, 'Benimkiler', count: counts[_View.b]),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tap_callsOnChanged_withTappedValue', (tester) async {
    _View? chosen;
    await _pump(tester, value: _View.a, onChanged: (v) => chosen = v);

    await tester.tap(find.text('Benimkiler'));

    expect(chosen, _View.b);
  });

  testWidgets('indicator_slidesToSelectedSegment', (tester) async {
    await _pump(tester, value: _View.a, onChanged: (_) {});
    final before = tester.getTopLeft(
      find.byKey(const Key('segment-indicator')),
    );

    await _pump(tester, value: _View.b, onChanged: (_) {});
    final after = tester.getTopLeft(find.byKey(const Key('segment-indicator')));

    expect(after.dx, greaterThan(before.dx));
  });

  testWidgets('count_showsBesideLabel_andInSemantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      value: _View.a,
      onChanged: (_) {},
      counts: {_View.a: 3},
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Gelen.*3')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('segments_haveTouchTargetOfAtLeast48', (tester) async {
    await _pump(tester, value: _View.a, onChanged: (_) {});

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
