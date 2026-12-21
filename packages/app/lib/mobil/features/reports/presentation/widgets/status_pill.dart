import 'package:flutter/material.dart';

import '../../data/report_list_item.dart';
import '../report_labels.dart';

/// Noktanın çapı.
const _dotSize = 8.0;

/// Bildirimin durumu: renkli nokta ve adı, hafif renkli hap içinde.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.14),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: _dotSize),
            ),
            const SizedBox(width: 6),
            // Çok dar ekranda ya da büyük yazıda alt satıra geçebilsin.
            Flexible(
              child: Text(
                statusLabel(status),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
