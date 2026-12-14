import 'package:campus_app/mobil/features/reports/data/report_assigner.dart';
import 'package:campus_app/mobil/features/reports/data/report_detail.dart';
import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/presentation/staff/staff_report_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'staff_reports_test.dart'
    show FakeReportAssigner, UnusedPicker, UnusedResolver;

final _detail = ReportDetail(
  id: 'r1',
  category: ReportCategory.ariza,
  status: ReportStatus.yeni,
  description: 'Lamba yanmıyor',
  place: 'B Blok',
  createdAt: DateTime(2026, 12, 13),
  photoUrl: '/files/r1.jpg',
  history: const [],
);

void main() {
  testWidgets('assignFromDetail_returnsToList_whenAlreadyTaken', (
    tester,
  ) async {
    // Arrange: liste yerine tek düğme; üzerine detayın eylemleri açılır.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: StaffReportActions(
                      detail: _detail,
                      assigner: FakeReportAssigner(const ReportAlreadyTaken()),
                      resolver: UnusedResolver(),
                      photoPicker: UnusedPicker(),
                      onChanged: () async {},
                    ),
                  ),
                ),
              ),
              child: const Text('liste'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('liste'));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('Üstlen'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(StaffReportActions), findsNothing);
    expect(
      find.text('Bu bildirimi başka bir görevli üstlendi'),
      findsOneWidget,
    );
  });
}
