import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'motion.dart';

/// Yükleme göstergesinin boyutu ve çizgi kalınlığı.
const _spinnerSize = 20.0;
const _spinnerStroke = 2.5;

/// Ana çağrı düğmesi: mavi geçiş zemin, basınca hafifçe küçülür, yüklenirken
/// içinde küçük dönen gösterge.
///
/// İçeride gerçek bir [FilledButton] durur (erişilebilirlik ve testler için);
/// geçiş zemini onun arkasına çizilir.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final inactive = onPressed == null;
    return Pressable(
      enabled: enabled,
      child: AnimatedOpacity(
        opacity: inactive ? 0.5 : 1,
        duration: quickDuration,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: campusGradient,
            borderRadius: BorderRadius.circular(controlRadius),
            boxShadow: enabled ? softShadows(context) : null,
          ),
          child: FilledButton(
            onPressed: isLoading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              shadowColor: Colors.transparent,
            ),
            child: _content(),
          ),
        ),
      ),
    );
  }

  Widget? _leading() {
    if (isLoading) {
      return const SizedBox.square(
        dimension: _spinnerSize,
        child: CircularProgressIndicator(
          strokeWidth: _spinnerStroke,
          color: Colors.white,
        ),
      );
    }
    if (icon == null) return null;
    return Icon(icon, size: _spinnerSize + 2);
  }

  Widget _content() {
    final leading = _leading();
    if (leading == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        const SizedBox(width: 10),
        Flexible(child: Text(label)),
      ],
    );
  }
}

/// Tonlu ikincil düğme: ana renk üzerinde yumuşak zemin. [danger] true ise
/// kırmızı tonludur (çıkış, silme gibi geri dönüşü zor eylemler).
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger ? scheme.error : scheme.primary;
    final button = FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        minimumSize: Size(expand ? double.infinity : 0, buttonHeight),
        elevation: 0,
      ),
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: _spinnerSize + 2),
                const SizedBox(width: 8),
                Flexible(child: Text(label)),
              ],
            ),
    );
    return Pressable(enabled: onPressed != null, child: button);
  }
}
