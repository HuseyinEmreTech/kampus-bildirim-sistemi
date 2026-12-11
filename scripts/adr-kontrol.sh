#!/usr/bin/env bash
# ADR dosyalarının şablona ve indekse uyduğunu denetler (#300).
# - durum: "Önerildi", "Kabul edildi" ya da "Yerini ADR-NN aldı" (00-adr-template.md)
# - title ile ilk başlık (H1) aynı, ikisi de dosya numarasıyla "ADR-NN:" başlar
# - şablondaki bölümler var: Durum, Bağlam, Seçenekler, Karar, Sonuçlar
# - numaralarda boşluk yok; boşluk varsa 00-index.md'de "ADR-NN ayrıldı" yazar
# - her ADR 00-index.md'de, numara sırasıyla ve dosyadaki durumla geçer
#
# Kullanım: bash scripts/adr-kontrol.sh [vault-klasörü]   (varsayılan: proje-bilgileri)
set -u

vault="${1:-$(cd "$(dirname "$0")/.." && pwd)/proje-bilgileri}"
indeks="$vault/00-index.md"
hata=0
hata() { printf '  ✗ %s\n' "$1"; hata=$((hata + 1)); }

# CRLF (Windows) satır sonları her okumada silinir.
oku() { tr -d '\r' < "$1"; }
on_bilgi() { oku "$1" | sed -n "/^---$/,/^---$/s/^$2: *//p" | head -1 | sed 's/^"\(.*\)"$/\1/'; }

# İndeks tablosundaki ADR satırları: ikinci sütunu "[ADR-NN: ...](adr/NN-....md)" olanlar.
# Düzyazıdaki ve başka tablolardaki ADR bağlantıları sayılmaz.
indeks_satirlari() { oku "$indeks" 2>/dev/null | grep -E '^\| [^|]* \| \[ADR-[0-9]{2}[^]]*\]\(adr/[0-9]{2}-'; }

echo "ADR kontrolü ($vault/adr)"
onceki=0
for dosya in "$vault"/adr/[0-9][0-9]-*.md; do
  [ -e "$dosya" ] || continue
  ad=$(basename "$dosya")
  no=${ad%%-*}
  [ "$no" = "00" ] && continue

  durum=$(on_bilgi "$dosya" durum)
  title=$(on_bilgi "$dosya" title)
  h1=$(oku "$dosya" | sed -n 's/^# //p' | head -1)

  if ! printf '%s' "$durum" | grep -Eqx 'Önerildi|Kabul edildi|Yerini ADR-[0-9]{2} aldı'; then
    hata "$ad: durum \"$durum\" şablonda yok (Önerildi | Kabul edildi | Yerini ADR-NN aldı)"
  fi
  [ "$title" = "$h1" ] || hata "$ad: title \"$title\" ile başlık \"$h1\" farklı"
  case "$h1" in "ADR-$no: "*) ;; *) hata "$ad: başlık \"ADR-$no: \" ile başlamıyor" ;; esac
  for bolum in Durum Bağlam Seçenekler Karar Sonuçlar; do
    oku "$dosya" | grep -qx "## $bolum" || hata "$ad: şablondaki \"## $bolum\" bölümü yok"
  done

  # Numara boşluğu: aradaki her numara için indekste "ADR-NN ayrıldı" gerekir.
  beklenen=$((10#$onceki + 1))
  while [ "$beklenen" -lt "$((10#$no))" ]; do
    eksik=$(printf '%02d' "$beklenen")
    grep -q "ADR-$eksik ayrıldı" "$indeks" 2>/dev/null || hata "ADR-$eksik yok; yazılmadıysa 00-index.md'ye \"ADR-$eksik ayrıldı\" ve nedenini yaz"
    beklenen=$((beklenen + 1))
  done
  onceki=$no

  satir=$(indeks_satirlari | grep -F "](adr/$ad)" | head -1)
  if [ -z "$satir" ]; then
    hata "$ad: 00-index.md'de yok"
    continue
  fi
  indeks_durum=$(printf '%s' "$satir" | awk -F'|' '{ gsub(/^ +| +$/, "", $(NF-1)); print $(NF-1) }')
  [ "$indeks_durum" = "$durum" ] || hata "$ad: indeksteki durum \"$indeks_durum\", dosyada \"$durum\""
done

# İndeksteki her ADR satırının dosyası var mı.
for yol in $(indeks_satirlari | sed -n 's/.*](\(adr\/[0-9][0-9]-[^)]*\)).*/\1/p'); do
  [ -e "$vault/$yol" ] || hata "00-index.md'deki $yol dosyası yok"
done

# İndeks sırası: ADR satırları numara sırasında mı.
sira=$(indeks_satirlari | sed 's/.*](adr\/\([0-9][0-9]\)-.*/\1/')
[ "$sira" = "$(printf '%s\n' "$sira" | sort -n)" ] || hata "00-index.md'de ADR'lar numara sırasında değil: $(printf '%s' "$sira" | tr '\n' ' ')"

echo
if [ "$hata" -gt 0 ]; then
  echo "Sonuç: $hata hata."
  exit 1
fi
echo "Sonuç: hata yok."
