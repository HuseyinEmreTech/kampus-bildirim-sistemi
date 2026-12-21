import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Yüzen menünün yüksekliği ve ekran kenarlarından boşluğu.
const floatingNavHeight = 68.0;
const _outerMargin = 16.0;
const _barRadius = 30.0;
const _glassBlur = 18.0;
const _indicatorInset = 6.0;

/// Menü etiketleri en fazla bu kadar büyür (Material menüsüyle aynı); daha
/// büyük yazıda menü yüksekliği taşardı.
const _maxLabelScale = 1.3;

/// Alt menüdeki bir sekme. [badge] verilirse simgenin köşesinde sayı çıkar;
/// sıfırken rozet görünmez.
class NavTab {
  const NavTab({required this.label, required this.icon, this.badge});

  final String label;
  final IconData icon;
  final ValueListenable<int>? badge;
}

/// Ekranın altında yüzen, cam etkili, yuvarlak köşeli alt menü.
///
/// Seçili sekmenin göstergesi sekmeler arasında kayar. Her sekme en az 48 dp,
/// ekran okuyucuya "düğme, seçili" olarak bildirilir.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<NavTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final glass = theme.colorScheme.surfaceContainerLowest.withValues(
      alpha: isDark ? 0.72 : 0.80,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _outerMargin,
        0,
        _outerMargin,
        _outerMargin / 2 + bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_barRadius),
          boxShadow: softShadows(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_barRadius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: _glassBlur, sigmaY: _glassBlur),
            child: Container(
              height: floatingNavHeight,
              decoration: BoxDecoration(
                color: glass,
                borderRadius: BorderRadius.circular(_barRadius),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: _maxLabelScale,
                child: _buildItems(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItems(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    final count = tabs.length;
    final x = count == 1 ? 0.0 : -1 + 2 * selectedIndex / (count - 1);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(_indicatorInset),
          child: AnimatedAlign(
            duration: animate ? switchDuration : Duration.zero,
            curve: Curves.easeOutCubic,
            alignment: Alignment(x, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: DecoratedBox(
                key: const Key('nav-indicator'),
                decoration: BoxDecoration(
                  gradient: campusGradient,
                  borderRadius: BorderRadius.circular(_barRadius - 6),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (final (index, tab) in tabs.indexed)
              Expanded(
                child: _NavItem(
                  tab: tab,
                  selected: index == selectedIndex,
                  onTap: () => onSelected(index),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final NavTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? Colors.white : theme.colorScheme.onSurfaceVariant;
    final icon = Icon(tab.icon, color: color, size: 24);
    final badge = tab.badge;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(_barRadius - 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              badge == null
                  ? icon
                  : ValueListenableBuilder<int>(
                      valueListenable: badge,
                      builder: (context, count, child) => Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        backgroundColor: campusAmber,
                        textColor: const Color(0xFF3A2600),
                        child: child,
                      ),
                      child: icon,
                    ),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
