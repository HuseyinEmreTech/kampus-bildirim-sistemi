import 'package:flutter/material.dart';

/// Nefes alma hareketinin süresi, büyüme oranı ve yarım nefes sayısı
/// (büyüme + küçülme = 2).
const _breathDuration = Duration(milliseconds: 800);
const _breathScale = 1.08;
const _breathHalfCycles = 4;

/// Boş ve hata durumlarındaki simgeyi hafifçe büyüyüp küçülterek canlı tutar.
///
/// Birkaç nefesten sonra durur (sonsuz döngü ekranı ve testleri hiç
/// "dinlenmeye" bırakmazdı); ekran kapanınca da durur. "Animasyonları kaldır"
/// açıksa simge sabit kalır.
class BreathingIcon extends StatefulWidget {
  const BreathingIcon({
    super.key,
    required this.icon,
    this.size = 64,
    this.color,
  });

  final IconData icon;
  final double size;
  final Color? color;

  @override
  State<BreathingIcon> createState() => _BreathingIconState();
}

class _BreathingIconState extends State<BreathingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _breathDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true, count: _breathHalfCycles);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return ScaleTransition(
      scale: Tween(
        begin: 1.0,
        end: _breathScale,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        width: widget.size * 1.8,
        height: widget.size * 1.8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.10),
        ),
        child: Icon(widget.icon, size: widget.size, color: color),
      ),
    );
  }
}
