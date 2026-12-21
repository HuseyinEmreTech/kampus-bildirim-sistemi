import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Parıltının bir turunun süresi.
const _shimmerDuration = Duration(milliseconds: 1300);

/// İskelet kutunun köşe yuvarlaklığı.
const _skeletonRadius = 12.0;

/// Yüklenen içeriğin yerinde duran, parıldayan gri kutu.
///
/// Sonsuz animasyon yalnızca görünürken çalışır; çağıran, iskeleti yalnızca
/// yüklenirken koyar. "Animasyonları kaldır" açıksa parıltı çalışmaz.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius});

  final double? width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1F2942) : const Color(0xFFE6EAF5);
    final glow = isDark ? const Color(0xFF2B3757) : const Color(0xFFF4F6FC);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius ?? _skeletonRadius),
      ),
      child: SizedBox(width: width, height: height),
    );
    if (MediaQuery.disableAnimationsOf(context)) return box;
    return _Shimmer(base: base, glow: glow, child: box);
  }
}

class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.base, required this.glow, required this.child});

  final Color base;
  final Color glow;
  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _shimmerDuration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1.5 + 3 * t, 0),
            end: Alignment(-0.5 + 3 * t, 0),
            colors: [widget.base, widget.glow, widget.base],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Kart biçiminde iskelet: solda kare, sağda üç satır.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SkeletonBox(width: 64, height: 64, radius: 16),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 18),
                  SizedBox(height: 10),
                  SkeletonBox(width: 120, height: 14),
                  SizedBox(height: 10),
                  SkeletonBox(width: 80, height: 14, radius: cardRadius),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yüklenen liste için [count] iskelet kart.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yükleniyor',
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [for (var i = 0; i < count; i++) const SkeletonCard()],
        ),
      ),
    );
  }
}
