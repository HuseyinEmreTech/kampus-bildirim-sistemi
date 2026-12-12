#!/usr/bin/env bash
# scripts/kapsam.sh --ozet için kendi kendini sınama: bilinen bir LCOV dosyasının özeti doğru mu.
# Çalıştırma: bash scripts/kapsam-test.sh
set -u
BETIK="$(cd "$(dirname "$0")" && pwd)/kapsam.sh"
d=$(mktemp -d)
cat > "$d/lcov.info" <<'LCOV'
SF:packages/domain/lib/a.dart
LF:10
LH:8
end_of_record
SF:packages/domain/lib/b.dart
LF:10
LH:2
end_of_record
SF:packages/server/lib/c.dart
LF:20
LH:20
end_of_record
LCOV
cikti=$(bash "$BETIK" --ozet "$d/lcov.info" 2>&1)
kalan=0
for beklenen in "packages/domain: %50.0 (10/20)" "packages/server: %100.0 (20/20)" "Toplam: %75.0 (30/40)"; do
  if printf '%s\n' "$cikti" | grep -qF "$beklenen"; then printf 'PASS %s\n' "$beklenen"
  else printf 'FAIL %s\n%s\n' "$beklenen" "$cikti"; kalan=$((kalan + 1)); fi
done
[ "$kalan" -eq 0 ]
