import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Uygulama logosu: dört köşe çizgisi (tarayıcı çerçevesi) ve ortada kehribar
/// konum iğnesi. Resim değil, vektör: her boyutta keskin.
///
/// [showTile] true ise logo, mavi geçişli yuvarlak köşeli bir karonun
/// üstünde (uygulama ikonu gibi); false ise yalnızca çerçeve ve iğne çizilir,
/// zemin çağıranındır.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.showTile = true});

  final double size;
  final bool showTile;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Kampüs Bildirim logosu',
      image: true,
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: AppLogoPainter(showTile: showTile),
        ),
      ),
    );
  }
}

/// Logonun çizimi; birim kare (0..1) üzerinde tasarlanıp ölçeklenir.
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({required this.showTile});

  final bool showTile;

  /// Çerçevenin sol-üst ve sağ-alt sınırı, köşe kolunun uzunluğu, çizgi
  /// kalınlığı ve köşe yarıçapı (birim kare oranı).
  static const _low = 0.205;
  static const _high = 0.795;
  static const _arm = 0.16;
  static const _stroke = 0.056;
  static const _corner = 0.09;

  /// İğnenin başının merkezi, yarıçapı, ucu ve deliğinin yarıçapı.
  static const _pinCenter = Offset(0.5, 0.415);
  static const _pinRadius = 0.146;
  static const _pinTipY = 0.70;
  static const _holeRadius = 0.06;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    if (showTile) _paintTile(canvas);
    _paintBrackets(canvas);
    _paintPin(canvas);
    canvas.restore();
  }

  void _paintTile(Canvas canvas) {
    const rect = Rect.fromLTWH(0, 0, 1, 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(0.22)),
      Paint()..shader = campusGradient.createShader(rect),
    );
  }

  void _paintBrackets(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Her köşe için (köşe noktası, yatay yön, dikey yön).
    for (final (x, y, dx, dy) in [
      (_low, _low, 1.0, 1.0),
      (_high, _low, -1.0, 1.0),
      (_low, _high, 1.0, -1.0),
      (_high, _high, -1.0, -1.0),
    ]) {
      final path = Path()
        ..moveTo(x, y + dy * _arm)
        ..lineTo(x, y + dy * _corner)
        ..quadraticBezierTo(x, y, x + dx * _corner, y)
        ..lineTo(x + dx * _arm, y);
      canvas.drawPath(path, paint);
    }
  }

  void _paintPin(Canvas canvas) {
    const cx = 0.5;
    final pin = Path()
      ..moveTo(cx, _pinTipY)
      ..cubicTo(
        cx - 0.07,
        0.62,
        _pinCenter.dx - _pinRadius,
        0.52,
        _pinCenter.dx - _pinRadius,
        _pinCenter.dy,
      )
      ..arcToPoint(
        Offset(_pinCenter.dx + _pinRadius, _pinCenter.dy),
        radius: const Radius.circular(_pinRadius),
      )
      ..cubicTo(_pinCenter.dx + _pinRadius, 0.52, cx + 0.07, 0.62, cx, _pinTipY)
      ..close();
    final hole = Path()
      ..addOval(Rect.fromCircle(center: _pinCenter, radius: _holeRadius));
    canvas.drawPath(
      Path.combine(PathOperation.difference, pin, hole),
      Paint()..color = campusAmber,
    );
  }

  @override
  bool shouldRepaint(AppLogoPainter oldDelegate) =>
      oldDelegate.showTile != showTile;
}
