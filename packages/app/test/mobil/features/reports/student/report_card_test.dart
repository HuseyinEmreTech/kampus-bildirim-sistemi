import 'package:campus_app/mobil/features/reports/data/report_list_item.dart';
import 'package:campus_app/mobil/features/reports/presentation/student/widgets/report_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ReportListItem _report({
  String? imageUrl,
  Map<String, String> imageHeaders = const {},
}) => ReportListItem(
  category: ReportCategory.ariza,
  status: ReportStatus.yeni,
  place: 'B Blok',
  createdAt: DateTime(2026, 12, 1),
  imageUrl: imageUrl,
  imageHeaders: imageHeaders,
);

Future<void> _pump(WidgetTester tester, ReportListItem report) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReportCard(report: report)),
      ),
    );

void main() {
  testWidgets('photoUrlVarsa_kartKucukResimGosterir', (tester) async {
    await _pump(tester, _report(imageUrl: 'https://example.invalid/r.jpg'));

    expect(find.byKey(const Key('report-thumbnail')), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('kucukResim_yetkiBasliginiGonderir', (tester) async {
    await _pump(
      tester,
      _report(
        imageUrl: 'https://example.invalid/r.jpg',
        imageHeaders: const {'Authorization': 'Bearer belirtec'},
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).headers, {
      'Authorization': 'Bearer belirtec',
    });
  });

  testWidgets('photoUrlYoksa_kategoriSimgesiKalir', (tester) async {
    await _pump(tester, _report());

    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.build_outlined), findsOneWidget);
  });
}
