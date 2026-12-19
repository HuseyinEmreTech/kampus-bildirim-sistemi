import 'package:campus_app/ortak/features/reports/presentation/report_card.dart'
    as shared;
import 'package:campus_app/ortak/features/reports/presentation/status_badge.dart';
import 'package:flutter/material.dart';

import '../../../data/report_list_item.dart';

export '../../../../../../ortak/features/reports/presentation/report_card.dart'
    show
        largeTextScaleThreshold,
        reportCategoryLabel,
        reportCategoryColor,
        reportStatusLabel;

const _statusStripWidth = 5.0;
const _cardPadding = 16.0;
const _categoryIconSize = 40.0;
const _categoryIconRadius = 12.0;

/// Öğrencinin bildirim kartı; durum şeridi görsel olarak da anlaşılır.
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
    final colorScheme = Theme.of(context).colorScheme;
    final categoryColor = shared.reportCategoryColor(report.category);
    final action = this.action;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: isSelected ? colorScheme.secondaryContainer : null,
      child: InkWell(
        onTap: onTap,
        mouseCursor: onTap == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        hoverColor: colorScheme.primary.withValues(alpha: 0.08),
        child: Stack(
          children: [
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
            Padding(
              padding: const EdgeInsets.fromLTRB(
                _cardPadding + _statusStripWidth,
                _cardPadding,
                _cardPadding,
                _cardPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _leading(categoryColor),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              shared.reportCategoryLabel(report.category),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge(status: report.status),
                      ?action,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.place,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _formatDate(report.createdAt),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Fotoğraf varsa küçük resim (yetki başlığıyla), yoksa ya da yüklenemezse
  /// kategori simgesi.
  Widget _leading(Color categoryColor) {
    final icon = _categoryIconBox(report.category, categoryColor);
    final imageUrl = report.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) return icon;

    return ClipRRect(
      key: const Key('report-thumbnail'),
      borderRadius: BorderRadius.circular(_categoryIconRadius),
      child: Image.network(
        imageUrl,
        headers: report.imageHeaders,
        width: _categoryIconSize,
        height: _categoryIconSize,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => icon,
      ),
    );
  }
}

Widget _categoryIconBox(ReportCategory category, Color color) => Container(
  width: _categoryIconSize,
  height: _categoryIconSize,
  decoration: BoxDecoration(
    color: color.withValues(alpha: 0.14),
    borderRadius: BorderRadius.circular(_categoryIconRadius),
  ),
  child: Icon(_categoryIcon(category), color: color),
);

IconData _categoryIcon(ReportCategory category) => switch (category) {
  ReportCategory.ariza => Icons.build_outlined,
  ReportCategory.temizlik => Icons.cleaning_services_outlined,
  ReportCategory.guvenlik => Icons.shield_outlined,
  ReportCategory.diger => Icons.more_horiz,
};

Color _statusColor(ReportStatus status) => switch (status) {
  ReportStatus.yeni => Colors.blue,
  ReportStatus.ustlenildi => Colors.orange,
  ReportStatus.cozuldu => Colors.green,
};

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}
