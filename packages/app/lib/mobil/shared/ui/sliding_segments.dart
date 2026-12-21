import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Kayan seçicideki tek seçenek: değeri, yazısı ve isteğe bağlı sayısı.
class Segment<T> {
  const Segment(this.value, this.label, {this.count});

  final T value;
  final String label;

  /// Yazının yanında küçük rozet olarak görünür (ör. bekleyen bildirim sayısı).
  final int? count;
}

/// Seçeneklerin altında kayan göstergeli iki ya da üç parçalı seçici
/// (ör. Gelen / Benimkiler, Tümü / Okunmamış).
class SlidingSegments<T> extends StatelessWidget {
  const SlidingSegments({
    super.key,
    required this.value,
    required this.onChanged,
    required this.segments,
  });

  final T value;
  final ValueChanged<T> onChanged;
  final List<Segment<T>> segments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = segments.indexWhere((s) => s.value == value);
    final animate = !MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: animate ? switchDuration : Duration.zero,
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  segments.length < 2
                      ? 0
                      : -1 + 2 * selected / (segments.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / segments.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    key: const Key('segment-indicator'),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(cardRadius - _inset),
                      boxShadow: softShadows(context),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final segment in segments)
                  Expanded(
                    child: _SegmentItem(
                      segment: segment.label,
                      count: segment.count,
                      selected: segment.value == value,
                      onTap: () => onChanged(segment.value),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Göstergenin seçiciden içeri girinti payı.
const _inset = 4.0;

/// Dokunma alanı en az 48 dp.
const _segmentHeight = 48.0;

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.segment,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String segment;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = this.count;
    final color = selected
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? segment : '$segment, $count',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(cardRadius),
        onTap: onTap,
        child: SizedBox(
          height: _segmentHeight,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    segment,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1,
                      ),
                      child: Text(
                        '$count',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: selected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
