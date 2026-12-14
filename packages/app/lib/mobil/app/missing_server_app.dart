import 'package:flutter/material.dart';

import '../shared/app_theme.dart';

/// Uygulama sunucu adresi (`API_URL`) verilmeden derlenince açılan ekran:
/// neyin eksik olduğunu ve nasıl verileceğini söyler.
class MissingServerApp extends StatelessWidget {
  const MissingServerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampüs Bildirim',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      home: const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Sunucu adresi verilmedi',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Uygulamayı sunucu adresiyle derleyin:\n'
                    '--dart-define=API_URL=https://<sunucu>',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
