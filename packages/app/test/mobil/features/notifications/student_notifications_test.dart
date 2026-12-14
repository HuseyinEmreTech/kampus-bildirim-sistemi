import 'package:campus_app/mobil/app/mobil_app.dart';
import 'package:campus_app/mobil/demo/demo_backend.dart';
import 'package:campus_app/mobil/demo/memory_session_store.dart';
import 'package:campus_app/mobil/features/auth/state/auth_controller.dart';
import 'package:campus_app/mobil/features/notifications/data/notification_item.dart';
import 'package:campus_app/mobil/features/notifications/data/notifications_source.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/report_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNotificationsSource implements NotificationsSource {
  FakeNotificationsSource({
    required this.notification,
    this.markReadSucceeds = true,
  });

  final NotificationItem notification;
  final bool markReadSucceeds;
  final markedIds = <String>[];
  int unreadCount = 1;

  @override
  Future<NotificationsResult> fetchFirstPage() async =>
      NotificationsLoaded(items: [notification], unreadCount: unreadCount);

  @override
  Future<bool> markRead(String notificationId) async {
    markedIds.add(notificationId);
    if (!markReadSucceeds) return false;
    unreadCount = 0;
    return true;
  }
}

final _notification = NotificationItem(
  id: 'n1',
  reportId: 'r3',
  message: resolvedNotificationMessage,
  createdAt: DateTime(2026, 10, 17),
  isRead: false,
);

Future<void> pumpStudentHome(
  WidgetTester tester,
  FakeNotificationsSource source,
) async {
  final demo = DemoBackend();
  final sources = MobilSources(
    auth: demo.auth,
    myReports: demo.myReports,
    creator: demo.creator,
    staffReports: demo.staffReports,
    assigner: demo.assigner,
    notifications: source,
    resolver: demo.resolver,
    photoPicker: demo.photoPicker,
    reportDetail: demo.reportDetail,
    gps: demo.gps,
    buildings: demo.buildings,
  );

  await tester.pumpWidget(
    MobilApp(auth: AuthController(MemorySessionStore()), sources: sources),
  );
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'E-posta'),
    'ogrenci@ornek.edu',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Şifre'),
    'parola1',
  );
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

Finder unreadBadge(String count) => find.descendant(
  of: find.byType(NavigationBar),
  matching: find.byWidgetPredicate((widget) {
    if (widget is! Badge || !widget.isLabelVisible) return false;
    final label = widget.label;
    return label is Text && label.data == count;
  }),
);

void main() {
  testWidgets('studentHome_showsUnreadBadge', (tester) async {
    await pumpStudentHome(
      tester,
      FakeNotificationsSource(notification: _notification),
    );

    expect(unreadBadge('1'), findsOneWidget);
  });

  testWidgets('notificationTap_opensReportDetail_andMarksRead', (tester) async {
    final source = FakeNotificationsSource(notification: _notification);
    await pumpStudentHome(tester, source);

    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(resolvedNotificationMessage));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsOneWidget);
    expect(source.markedIds, ['n1']);
  });

  testWidgets('notificationTap_opensDetail_evenIfMarkReadFails', (
    tester,
  ) async {
    final source = FakeNotificationsSource(
      notification: _notification,
      markReadSucceeds: false,
    );
    await pumpStudentHome(tester, source);

    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(resolvedNotificationMessage));
    await tester.pumpAndSettle();

    expect(find.byType(ReportDetailScreen), findsOneWidget);
    expect(source.markedIds, ['n1']);
  });

  testWidgets('badge_updates_afterMarkRead', (tester) async {
    await pumpStudentHome(
      tester,
      FakeNotificationsSource(notification: _notification),
    );
    expect(unreadBadge('1'), findsOneWidget);

    await tester.tap(find.text('Bildirimler'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(resolvedNotificationMessage));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(unreadBadge('1'), findsNothing);
  });
}
