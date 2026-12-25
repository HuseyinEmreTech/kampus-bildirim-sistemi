// Üçüncü taraf GitHub Action'lar kayan etiketle (@v2 gibi) kullanılırsa etiketin
// işaret ettiği commit her an değişebilir; derleme değişmeden bozulur. SonarCloud
// S7637 bu yüzden tam 40 karakterlik commit SHA'sı ister (#389). actions/*
// resmi action'ları GitHub'ın kendisi tarafından yönetildiği için muaftır.
// Veritabanı gerektirmez; CI'da (-x db) da çalışır.
import 'dart:io';

import 'package:test/test.dart';

void main() {
  final workflowKlasoru = Directory('../../.github/workflows');
  // "uses: owner/repo@ref" satırı; baştaki "-" liste öğesi, sonda "# v2" gibi
  // sürüm yorumu olabilir.
  final usesKalibi = RegExp(r'^\s*(?:-\s+)?uses:\s*([^\s#]+)');
  final shaKalibi = RegExp(r'^[0-9a-f]{40}$');

  test('workflowUcuncuTarifActionlar_tamCommitShaIleSabitlenmis', () {
    final dosyalar =
        workflowKlasoru
            .listSync()
            .whereType<File>()
            .where((dosya) => dosya.path.endsWith('.yml'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    final sabitlenmemis = <String>[];
    for (final dosya in dosyalar) {
      for (final satir in dosya.readAsLinesSync()) {
        final eslesme = usesKalibi.firstMatch(satir);
        if (eslesme == null) continue;
        final ref = eslesme.group(1)!;
        // Resmi action'lar (actions/*) bu kurala tabi değildir.
        if (ref.startsWith('actions/')) continue;
        final surum = ref.split('@').last;
        if (!shaKalibi.hasMatch(surum)) {
          sabitlenmemis.add('${dosya.path.split('/').last}: $ref');
        }
      }
    }

    expect(
      sabitlenmemis,
      isEmpty,
      reason:
          'Üçüncü taraf actionlar tam commit SHA ile sabitlenmeli: '
          '${sabitlenmemis.join(', ')}',
    );
  });
}
