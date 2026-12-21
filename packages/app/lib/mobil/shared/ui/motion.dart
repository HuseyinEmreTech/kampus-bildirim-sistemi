import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Girişte öğenin kayacağı mesafe.
const _enterOffset = 18.0;

/// Basılı öğenin küçüleceği oran.
const _pressedScale = 0.97;

/// Listede en fazla bu kadar öğe sırayla gelir; sonrakiler gecikmesiz.
const _staggerMaxItems = 10;

/// Öğeyi aşağıdan süzülerek ve solarak gösterir. Bir kez oynar.
///
/// Telefonda "animasyonları kaldır" açıksa öğe hemen görünür.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = _enterOffset,
  });

  /// Listede [index]. öğe için kademeli gecikme verir.
  // ignore: prefer_const_constructors_in_immutables
  FadeSlideIn.staggered({super.key, required int index, required this.child})
    : delay = staggerStep * (index < _staggerMaxItems ? index : 0),
      offset = _enterOffset;

  final Widget child;
  final Duration delay;

  /// Başlangıçta aşağıda durduğu mesafe.
  final double offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    final total = enterDuration + widget.delay;
    _controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        widget.delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.offset),
          child: child,
        ),
      ),
    );
  }
}

/// Dokunulduğunda hafifçe küçülen sarmalayıcı; dokunuşları engellemez.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? _pressedScale : 1,
        duration: animate ? quickDuration : Duration.zero,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Hatada yatay sallanma: [trigger] her arttığında bir kez oynar.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

/// Sallanmanın süresi, genliği ve kaç kez gidip geleceği.
const _shakeDuration = Duration(milliseconds: 420);
const _shakeAmplitude = 8.0;
const _shakeCycles = 3;

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _shakeDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hata mesajıyla birlikte oluşturulduysa ilk gösterimde de sallanır.
    if (!_started && widget.trigger > 0) {
      _started = true;
      if (!MediaQuery.disableAnimationsOf(context)) _controller.forward();
    }
  }

  bool _started = false;

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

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
        final dx =
            _shakeAmplitude *
            (1 - t) *
            math.sin(t * _shakeCycles * 2 * math.pi);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
