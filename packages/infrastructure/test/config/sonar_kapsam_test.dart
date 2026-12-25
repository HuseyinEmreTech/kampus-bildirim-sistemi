// SonarCloud yalnızca sonar.sources'taki yolları tarar; C#, Android ve CI
// dosyaları dışarıda kalırsa güvenlik bulguları görünmez (#389). Veritabanı
// gerektirmez.
import 'dart:io';

import 'package:test/test.dart';

void main() {
  final satirlar = File('../../sonar-project.properties').readAsLinesSync();
  String deger(String anahtar) =>
      satirlar.firstWhere((s) => s.startsWith('$anahtar=')).split('=')[1];

  test('sonarSources_csharpAndroidVeCiDosyalariniKapsar', () {
    final sources = deger('sonar.sources').split(',');

    expect(sources, contains('services/rapor-istatistik/src'));
    expect(sources, contains('packages/app/android/app/src/main'));
    expect(sources, contains('packages/app/android/app/build.gradle.kts'));
    expect(sources, contains('.github/workflows'));
  });

  test('sonarExclusions_androidKlasoruTumuyleDisaridaDegil', () {
    expect(
      deger('sonar.exclusions').split(','),
      isNot(contains('**/android/**')),
    );
  });
}
