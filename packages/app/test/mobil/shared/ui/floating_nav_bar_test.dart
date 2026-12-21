import 'package:campus_app/mobil/shared/ui/floating_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  int selected = 0,
  ValueChanged<int>? onSelected,
  ValueNotifier<int>? badge,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          tabs: [
            const NavTab(label: 'Liste', icon: Icons.list_alt),
            NavTab(
              label: 'Bildirimler',
              icon: Icons.notifications,
              badge: badge,
            ),
            const NavTab(label: 'Profil', icon: Icons.person_outline),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('tap_reportsTappedIndex', (tester) async {
    int? tapped;
    await _pump(tester, onSelected: (index) => tapped = index);

    await tester.tap(find.text('Profil'));

    expect(tapped, 2);
  });

  testWidgets('selected_isMarkedForScreenReader', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, selected: 1);

    expect(
      tester.getSemantics(find.text('Bildirimler')),
      isSemantics(
        label: 'Bildirimler',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('badge_showsCount_andHidesWhenZero', (tester) async {
    final badge = ValueNotifier(3);
    await _pump(tester, badge: badge);

    expect(find.text('3'), findsOneWidget);

    badge.value = 0;
    await tester.pump();

    expect(find.text('3'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('indicator_slidesToSelectedTab', (tester) async {
    await _pump(tester, selected: 0);
    await tester.pumpAndSettle();
    final first = tester.getCenter(find.byKey(const Key('nav-indicator')));

    await _pump(tester, selected: 2);
    await tester.pump(const Duration(milliseconds: 80));
    final during = tester.getCenter(find.byKey(const Key('nav-indicator')));
    await tester.pumpAndSettle();
    final last = tester.getCenter(find.byKey(const Key('nav-indicator')));

    expect(during.dx, greaterThan(first.dx));
    expect(during.dx, lessThan(last.dx));
  });

  testWidgets('items_meetTapTargetSize', (tester) async {
    await _pump(tester);

    for (final label in ['Liste', 'Bildirimler', 'Profil']) {
      final size = tester.getSize(
        find
            .ancestor(of: find.text(label), matching: find.byType(InkResponse))
            .first,
      );
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
  });
}
