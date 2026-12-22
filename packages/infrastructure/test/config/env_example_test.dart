// .env.example kabukta `source` ile yüklenir (README "Sunucu"); adresteki `&`
// tırnaksız yazılırsa komutu böler ve DATABASE_URL boş kalır. Veritabanı
// gerektirmez; CI'da (-x db) da çalışır.
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('envExample_databaseUrl_tekTirnakIcindedir', () {
    final satir = File('../../.env.example')
        .readAsLinesSync()
        .firstWhere((s) => s.startsWith('DATABASE_URL='));

    expect(satir, matches(RegExp(r"^DATABASE_URL='[^']+'$")));
  });
}
