#!/usr/bin/env bash
# scripts/dokuman-kontrol.sh için kendi kendini sınama: geçici bir depo kurar, her senaryoda
# beklenen çıkış kodunu kontrol eder. Çalıştırma: bash scripts/dokuman-kontrol-test.sh
set -u
BETIK="$(cd "$(dirname "$0")" && pwd)/dokuman-kontrol.sh"
gecen=0
kalan=0

bekle() { # bekle <ad> <beklenen-kod> <depo> [betik argümanları...]
  local ad="$1" beklenen="$2" d="$3" cikti kod
  shift 3
  cikti=$(cd "$d" && bash "$BETIK" "$@" 2>&1); kod=$?
  if [ "$kod" -eq "$beklenen" ]; then
    gecen=$((gecen + 1)); printf 'PASS %s\n' "$ad"
  else
    kalan=$((kalan + 1)); printf 'FAIL %s (beklenen %s, gelen %s)\n%s\n' "$ad" "$beklenen" "$kod" "$cikti"
  fi
}

bekle_uyari() { # bekle_uyari <ad> <depo> [betik argümanları...]
  local ad="$1" d="$2" cikti kod
  shift 2
  cikti=$(cd "$d" && bash "$BETIK" "$@" 2>&1); kod=$?
  if [ "$kod" -eq 0 ] &&
    printf '%s\n' "$cikti" | grep -Fq "  ! Sunucu uçları ya da openapi.yaml değişti" &&
    printf '%s\n' "$cikti" | grep -Fq "Sonuç: hata yok."; then
    gecen=$((gecen + 1)); printf 'PASS %s\n' "$ad"
  else
    kalan=$((kalan + 1)); printf 'FAIL %s (beklenen uyarı, gelen kod %s)\n%s\n' "$ad" "$kod" "$cikti"
  fi
}

api_dok() { # api_dok <depo> "<yol>|<METOT>"...
  local d="$1" s; shift
  printf -- '---\ntitle: "API"\ndurum: Güncel\n---\n\n# API\n\n| Endpoint | Metot | Rol | Açıklama |\n| --- | --- | --- | --- |\n' > "$d/proje-bilgileri/05-api-design.md"
  for s in "$@"; do printf '| `%s` | %s | Herkes | ne |\n' "${s%%|*}" "${s#*|}" >> "$d/proje-bilgileri/05-api-design.md"; done
}

openapi() { # openapi <depo> "<yol>|<metot>,<metot>"...
  local d="$1" s m; shift
  printf 'openapi: 3.0.3\npaths:\n' > "$d/packages/server/openapi.yaml"
  for s in "$@"; do
    printf '  %s:\n' "${s%%|*}" >> "$d/packages/server/openapi.yaml"
    for m in $(printf '%s' "${s#*|}" | tr ',' ' '); do
      printf '    %s:\n      summary: ne\n' "$m" >> "$d/packages/server/openapi.yaml"
    done
  done
  printf 'components:\n  schemas:\n    Hata:\n      type: object\n' >> "$d/packages/server/openapi.yaml"
}

depo() { # tutarlı bir depo: iki uç, başlıklar doğru, ilk commit origin/main
  local d; d=$(mktemp -d)
  mkdir -p "$d/proje-bilgileri" "$d/packages/server/lib/src/endpoint"
  printf -- '---\ntitle: "Kapsam"\ndurum: Güncel\n---\n\n# Kapsam\n' > "$d/proje-bilgileri/01-kapsam.md"
  api_dok "$d" "/health|GET" "/api/reports|GET" "/api/reports|POST"
  openapi "$d" "/health|get" "/api/reports|get,post"
  echo "// uç" > "$d/packages/server/lib/src/endpoint/a.dart"
  git -C "$d" init -q -b main
  git -C "$d" config user.email test@ornek.edu; git -C "$d" config user.name test
  git -C "$d" add -A; git -C "$d" commit -qm "chore: başlangıç"
  git -C "$d" update-ref refs/remotes/origin/main HEAD
  printf '%s' "$d"
}

d=$(depo); bekle "tutarlı depo geçer" 0 "$d"

d=$(depo); openapi "$d" "/health|get" "/api/reports|get,post" "/files/{id}|get"
bekle "openapi'de olup dokümanda olmayan uç reddedilir" 1 "$d"

d=$(depo); api_dok "$d" "/health|GET" "/api/reports|GET" "/api/reports|POST" "/api/eski|DELETE"
bekle "dokümanda olup openapi'de olmayan uç reddedilir" 1 "$d"

d=$(depo); api_dok "$d" "/health|GET" "/api/reports|GET" "/api/reports|PUT"
bekle "metot farkı reddedilir" 1 "$d"

d=$(depo); sed -i 's/^# Kapsam/# Proje Kapsamı/' "$d/proje-bilgileri/01-kapsam.md"
bekle "numaralı dokümanda title ile başlık farklıysa reddedilir" 1 "$d"

d=$(depo); git -C "$d" switch -qc feature/1-uc
echo "// yeni uç" >> "$d/packages/server/lib/src/endpoint/a.dart"; git -C "$d" commit -qam "feat: uç"
bekle_uyari "uç değişip 05 değişmezse --degisen uyarır" "$d" --degisen origin/main

d=$(depo); git -C "$d" switch -qc feature/1-uc
echo "// yeni uç" >> "$d/packages/server/lib/src/endpoint/a.dart"
echo "ek" >> "$d/proje-bilgileri/05-api-design.md"; git -C "$d" commit -qam "feat: uç ve doküman"
bekle "uç ile birlikte 05 değişirse --degisen geçer" 0 "$d" --degisen origin/main

d=$(depo); bekle "--degisen bulunamayan referansla sessizce geçmez" 1 "$d" --degisen yokboyle-ref

d=$(depo); printf '# Kapsam\n' > "$d/proje-bilgileri/01-kapsam.md"
bekle "numaralı dokümanda title yoksa reddedilir" 1 "$d"

d=$(depo); sed -i 's/$/\r/' "$d/proje-bilgileri/01-kapsam.md"
bekle "CRLF satır sonlu tutarlı doküman geçer" 0 "$d"

d=$(depo); sed -i 's/^# Kapsam/# Proje Kapsamı/; s/$/\r/' "$d/proje-bilgileri/01-kapsam.md"
bekle "CRLF satır sonlu dokümanda title ile başlık farkı yakalanır" 1 "$d"

printf '\n%s geçti, %s kaldı\n' "$gecen" "$kalan"
[ "$kalan" -eq 0 ]
