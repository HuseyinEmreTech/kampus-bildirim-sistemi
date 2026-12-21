import 'package:flutter/material.dart';

/// Geniş ekranda (tablet, yatay telefon) içeriğin en fazla genişliği;
/// form ve metin satırları okunur kalsın.
const readableContentWidth = 640.0;

/// İçeriği yatayda ortalar ve [readableContentWidth]'ten geniş olmasına izin
/// vermez; telefonda bütün ekranı kullanır. Yükseklik değişmez.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: readableContentWidth),
        child: SizedBox.expand(child: child),
      ),
    );
  }
}
