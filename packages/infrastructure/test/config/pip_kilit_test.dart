// pip install -r ile sürüm aralığı içeren dosya kurmak, derleme anında PyPI'dan
// o güne ait sürümleri çözer; bağımlılık zinciri değişirse kod değişmeden
// derleme bozulur ya da farkında olunmayan bir sürüm kurulur. SonarCloud S8544
// bu yüzden hash'li kilit ister: kurulum --require-hashes ile yapılır ve kilit
// dosyasındaki her paket sha256 hash'iyle sabitlenir (#389). Veritabanı
// gerektirmez; CI'da (-x db) da çalışır.
import 'dart:io';

import 'package:test/test.dart';

void main() {
  final workflowKlasoru = Directory('../../.github/workflows');
  final repoKoku = Directory('../..');
  // "python -m pip install ... -r <dosya>" satırı; YAML'da komut çift tırnaklı
  // olabilir (sondaki tırnak yakalanmaz).
  final pipKalibi = RegExp(r'pip install\b.*\s-r\s+([^"\s]+)');
  // "paket==sürüm" satırı; kilit dosyasında her paket sabit sürümlüdür.
  final paketKalibi = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*==');

  // ".lock.txt" dosyalarını repo kökünde toplar; .git ve .dart_tool gibi
  // gizli klasörlere inmez.
  void kilitleriTopla(Directory klasor, List<File> sonuclar) {
    for (final varlik in klasor.listSync()) {
      if (varlik is Directory) {
        if (!varlik.path.split(Platform.pathSeparator).last.startsWith('.')) {
          kilitleriTopla(varlik, sonuclar);
        }
      } else if (varlik is File && varlik.path.endsWith('.lock.txt')) {
        sonuclar.add(varlik);
      }
    }
  }

  test('workflowPipKurulumlari_hashliKilitDosyasiKullanir', () {
    final dosyalar =
        workflowKlasoru
            .listSync()
            .whereType<File>()
            .where((dosya) => dosya.path.endsWith('.yml'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    final sorunlu = <String>[];
    for (final dosya in dosyalar) {
      for (final satir in dosya.readAsLinesSync()) {
        final eslesme = pipKalibi.firstMatch(satir);
        if (eslesme == null) continue;
        final girdi = eslesme.group(1)!;
        final yer = dosya.path.split('/').last;
        if (!satir.contains('--require-hashes')) {
          sorunlu.add('$yer: pip install -r $girdi --require-hashes içermiyor');
        } else if (!girdi.endsWith('.lock.txt')) {
          sorunlu.add('$yer: $girdi hash\'li kilit (.lock.txt) dosyası değil');
        }
      }
    }

    expect(
      sorunlu,
      isEmpty,
      reason:
          'pip install -r komutları --require-hashes ile .lock.txt '
          'kurmalı (SonarCloud S8544): ${sorunlu.join(', ')}',
    );
  });

  test('pipKilitDosyalari_paketlerSha256HashIleSabitlenmis', () {
    final kilitler = <File>[];
    kilitleriTopla(repoKoku, kilitler);
    expect(kilitler, isNotEmpty, reason: 'Repoda en az bir .lock.txt olmalı');

    final hashsiz = <String>[];
    for (final kilit in kilitler) {
      // pip-compile çıktısında hash'ler "\" ile devam edilen satırlardadır;
      // paket satırı ve devam satırları tek mantıksal satır sayılır.
      final mantiksalSatirlar = <String>[];
      var tampon = '';
      for (final satir in kilit.readAsLinesSync()) {
        if (satir.endsWith(' \\')) {
          tampon += '${satir.substring(0, satir.length - 2)} ';
        } else {
          tampon += satir;
          mantiksalSatirlar.add(tampon);
          tampon = '';
        }
      }

      for (final satir in mantiksalSatirlar) {
        final kirpilmis = satir.trim();
        final yorum =
            kirpilmis.isEmpty ||
            kirpilmis.startsWith('#') ||
            kirpilmis.startsWith('-');
        if (yorum) continue;
        if (paketKalibi.hasMatch(kirpilmis) &&
            !satir.contains('--hash=sha256:')) {
          hashsiz.add(
            '${kilit.path.split('/').last}: ${kirpilmis.split(' ').first}',
          );
        }
      }
    }

    expect(
      hashsiz,
      isEmpty,
      reason:
          'Kilit dosyasındaki her paket --hash=sha256: ile sabitlenmeli '
          '(SonarCloud S8544): ${hashsiz.join(', ')}',
    );
  });
}
