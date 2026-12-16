import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _statusStripKey = Key('report-status-strip');

ReportListItem _report(ReportStatus status) => ReportListItem(
  id: 'r1',
  category: ReportCategory.ariza,
  status: status,
  place: 'A Blok',
  createdAt: DateTime(2026, 10, 15),
);

void main() {
  testWidgets('kart_durum_seridi_durum_rengini_alir', (tester) async {
    for (final (status, color) in [
      (ReportStatus.yeni, Colors.blue),
      (ReportStatus.ustlenildi, Colors.orange),
      (ReportStatus.cozuldu, Colors.green),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ReportCard(report: _report(status))),
        ),
      );

      expect(
        tester.widget<Container>(find.byKey(_statusStripKey)).color,
        color,
      );
    }
  });
}
