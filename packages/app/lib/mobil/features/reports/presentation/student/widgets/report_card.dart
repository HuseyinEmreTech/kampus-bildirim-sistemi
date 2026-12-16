import 'package:campus_app/ortak/features/reports/presentation/report_card.dart'
    as shared;
import 'package:flutter/material.dart';

import '../../../data/report_list_item.dart';

export '../../../../../../ortak/features/reports/presentation/report_card.dart'
    show
        largeTextScaleThreshold,
        reportCategoryLabel,
        reportCategoryColor,
        reportStatusLabel;

const _statusStripWidth = 5.0;

/// Mobil bildirim kartı; ortak kartın davranışını koruyarak durum şeridi
/// ekler.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.isSelected = false,
    this.action,
  });

  final ReportListItem report;
  final VoidCallback? onTap;
  final bool isSelected;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        shared.ReportCard(
          report: report,
          onTap: onTap,
          isSelected: isSelected,
          action: action,
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _statusStripWidth,
          child: Container(
            key: const Key('report-status-strip'),
            color: _statusColor(report.status),
          ),
        ),
      ],
    );
  }
}

Color _statusColor(ReportStatus status) => switch (status) {
  ReportStatus.yeni => Colors.blue,
  ReportStatus.ustlenildi => Colors.orange,
  ReportStatus.cozuldu => Colors.green,
};
