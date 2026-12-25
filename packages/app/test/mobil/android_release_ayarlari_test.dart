// Release APK'nın güvenlik ayarları kaynak dosyalarda açıkça yazılı kalsın (#389).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manifest_cleartextTraffic_isDisabled', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:usesCleartextTraffic="false"'));
  });

  test('releaseBuild_minifyAndShrink_areEnabled', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    expect(gradle, contains('isMinifyEnabled = true'));
    expect(gradle, contains('isShrinkResources = true'));
  });
}
