import 'package:flutter/material.dart';

import '../../../../../shared/app_theme.dart';
import '../../../data/report_list_item.dart';
import '../../report_labels.dart';

/// Üç özet kutusu: yüklenen listedeki Yeni, Üstlenildi ve Çözüldü sayıları.
class StatusSummary extends StatelessWidget {
  const StatusSummary({super.key, required this.items});

  final List<ReportListItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          for (final (index, status) in ReportStatus.values.indexed) ...[
            if (index > 0) const SizedBox(width: 10),
            Expanded(
              child: _SummaryTile(
                key: Key('summary-${status.name}'),
                status: status,
                count: items.where((item) => item.status == status).length,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({super.key, required this.status, required this.count});

  final ReportStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(status);
    return Semantics(
      label: '${statusLabel(status)}: $count bildirim',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(cardRadius * 0.75),
            boxShadow: softShadows(context),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 8),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        statusLabel(status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '$count',
                  key: const Key('summary-count'),
                  style: theme.textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
