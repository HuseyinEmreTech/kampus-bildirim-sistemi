#!/usr/bin/env bash
# Bütün Dart paketlerinin testlerini kapsamla koşar, tek bir coverage/lcov.info üretir ve özetini
# yazar (#300). SonarCloud işi (sonar.yml) de bu betiği kullanır; yerelde aynı sayı elde edilir.
# Python servisinin kapsamı ayrıca services/python-report-service/coverage.xml'e yazılır.
#
# Kullanım (repo kökünden):
#   bash scripts/kapsam.sh                 # testleri koş, coverage/lcov.info yaz, özet bas
#   bash scripts/kapsam.sh --ozet <lcov>   # yalnızca var olan bir LCOV dosyasının özeti
# infrastructure'ın veritabanı testleri için DATABASE_URL tanımlı olmalı (README, "Testler").
set -eu

ozet() { # ozet <lcov>: paket başına ve toplam satır kapsamı
  awk '
    /^SF:/ { split(substr($0, 4), p, "/"); paket = p[1] "/" p[2] }
    /^LF:/ { lf[paket] += substr($0, 4); toplam_lf += substr($0, 4) }
    /^LH:/ { lh[paket] += substr($0, 4); toplam_lh += substr($0, 4) }
    END {
      for (k in lf) printf "  %s: %%%.1f (%d/%d)\n", k, (lf[k] ? 100 * lh[k] / lf[k] : 0), lh[k], lf[k] | "sort"
      close("sort")
      printf "Toplam: %%%.1f (%d/%d)\n", (toplam_lf ? 100 * toplam_lh / toplam_lf : 0), toplam_lh, toplam_lf
    }
  ' "$1"
}

if [ "${1:-}" = "--ozet" ]; then
  ozet "${2:?--ozet bir LCOV dosyası ister}"
  exit 0
fi

cd "$(dirname "$0")/.."
mkdir -p coverage
: > coverage/lcov.info
for pkg in packages/app packages/application packages/contracts packages/domain packages/infrastructure packages/server; do
  if ! find "$pkg/test" -name '*_test.dart' 2>/dev/null | grep -q .; then
    echo "$pkg: test dosyası yok, atlandı"
    continue
  fi
  (cd "$pkg" && flutter test --coverage)
  # Paket içindeki göreli yollar repo köküne göre yazılır; Sonar dosyaları böyle eşler.
  awk -v p="$pkg" '/^SF:/ { sub(/^SF:/, ""); print "SF:" p "/" $0; next } { print }' "$pkg/coverage/lcov.info" >> coverage/lcov.info
done

(cd services/python-report-service && python -m pytest -q --cov=app --cov-report=xml:coverage.xml --cov-report=term)

echo
echo "Dart satır kapsamı (coverage/lcov.info):"
ozet coverage/lcov.info
