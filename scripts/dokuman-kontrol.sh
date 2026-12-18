#!/usr/bin/env bash
# Dokümanların kodla tutarlı olduğunu denetler (#300).
# - 05-api-design.md "Endpoint'ler" tablosu ile packages/server/openapi.yaml aynı (yol + metot) uçları anlatır
# - proje-bilgileri/NN-*.md dosyalarında ön bilgideki title ile ilk başlık (H1) aynıdır
# - --degisen <ref>: dal sunucu uçlarını ya da openapi.yaml'ı değiştirip 05-api-design.md'ye
#   dokunmuyorsa hata (AGENTS.md: davranış değişirse doküman aynı PR'da güncellenir)
#
# Kullanım (repo kökünden): bash scripts/dokuman-kontrol.sh [--degisen origin/main]
set -u

degisen=""
if [ "${1:-}" = "--degisen" ]; then degisen="${2:?--degisen bir git referansı ister}"; fi

api_dok="proje-bilgileri/05-api-design.md"
openapi="packages/server/openapi.yaml"
hata=0
hata() { printf '  ✗ %s\n' "$1"; hata=$((hata + 1)); }
uyari() { printf '  ! %s\n' "$1"; }

echo "Doküman kontrolü"

# "| `/yol` | GET | ..." satırlarından "GET /yol".
dok_uclari=$(sed -n 's/^| `\(\/[^`]*\)` | \([A-Z]*\) |.*/\2 \1/p' "$api_dok" | sort -u)
# paths: altındaki "  /yol:" ve onun altındaki "    get:" satırlarından "GET /yol".
api_uclari=$(awk '
  /^[^ ]/ { paths = ($0 == "paths:") ; next }
  paths && /^  \/.*:$/ { yol = substr($0, 3, length($0) - 3); next }
  paths && /^    (get|post|put|patch|delete):$/ { m = substr($0, 5, length($0) - 5); print toupper(m), yol }
' "$openapi" | sort -u)

while read -r uc; do
  [ -n "$uc" ] && hata "openapi.yaml'da var, $api_dok tablosunda yok: $uc"
done < <(comm -13 <(printf '%s\n' "$dok_uclari") <(printf '%s\n' "$api_uclari"))
while read -r uc; do
  [ -n "$uc" ] && hata "$api_dok tablosunda var, openapi.yaml'da yok: $uc"
done < <(comm -23 <(printf '%s\n' "$dok_uclari") <(printf '%s\n' "$api_uclari"))

for dosya in proje-bilgileri/[0-9][0-9]-*.md; do
  [ -e "$dosya" ] || continue
  # CRLF (Windows) satır sonu silinir; yoksa ön bilgi okunamaz ve denetim sessizce atlanır.
  title=$(tr -d '\r' < "$dosya" | sed -n '/^---$/,/^---$/s/^title: *//p' | head -1 | sed 's/^"\(.*\)"$/\1/')
  h1=$(tr -d '\r' < "$dosya" | sed -n 's/^# //p' | head -1)
  if [ -z "$title" ]; then
    hata "$dosya: ön bilgide title yok"
  elif [ "$title" != "$h1" ]; then
    hata "$dosya: title \"$title\" ile başlık \"$h1\" farklı"
  fi
done

if [ -n "$degisen" ]; then
  # Referans yoksa (fetch-depth, fork) kural sessizce atlanmasın.
  degisenler=$(git diff --name-only "$degisen"...HEAD 2>&1) || hata "--degisen: $degisen ile karşılaştırılamadı ($degisenler)"
  if printf '%s\n' "$degisenler" | grep -Eq "^($openapi|packages/server/lib/src/endpoint/)" &&
    ! printf '%s\n' "$degisenler" | grep -qx "$api_dok"; then
    uyari "Sunucu uçları ya da openapi.yaml değişti ama $api_dok değişmedi; davranış değiştiyse aynı PR'da güncelle"
  fi
fi

echo
if [ "$hata" -gt 0 ]; then
  echo "Sonuç: $hata hata."
  exit 1
fi
echo "Sonuç: hata yok."
