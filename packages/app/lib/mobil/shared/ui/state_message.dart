import 'package:flutter/material.dart';

import 'breathing.dart';

/// Nefes alan simgenin boyutu.
const _iconSize = 40.0;

/// Kenarlardan varsayılan yatay boşluk.
const _defaultPadding = EdgeInsets.symmetric(horizontal: 32);

/// Boş ya da hata durumu: yuvarlak zeminde simge, başlık, isteğe bağlı
/// açıklama ve düğme.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
    this.action,
    this.padding = _defaultPadding,
    this.mainAxisSize = MainAxisSize.min,
  });

  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;
  final EdgeInsetsGeometry padding;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = this.hint;
    final action = this.action;
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: mainAxisSize,
        children: [
          BreathingIcon(icon: icon, size: _iconSize),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action],
        ],
      ),
    );
  }
}
