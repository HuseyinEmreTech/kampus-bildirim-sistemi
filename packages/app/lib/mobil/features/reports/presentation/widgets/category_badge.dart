import 'package:flutter/material.dart';

import '../../data/report_list_item.dart';
import '../report_labels.dart';

/// Kategori simgesinin kutusu.
const _badgeSize = 48.0;

/// Kategorinin renginde yumuşak köşeli kutu içinde simgesi (kart ve detay).
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.size = _badgeSize,
  });

  final ReportCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(categoryIcon(category), color: color),
    );
  }
}
