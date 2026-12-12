#!/usr/bin/env bash
# scripts/adr-kontrol.sh için kendi kendini sınama: geçici bir vault kurar, her senaryoda
# beklenen çıkış kodunu kontrol eder. Çalıştırma: bash scripts/adr-kontrol-test.sh
set -u
BETIK="$(cd "$(dirname "$0")" && pwd)/adr-kontrol.sh"
gecen=0
kalan=0

bekle() { # bekle <ad> <beklenen-kod> <vault>
  local ad="$1" beklenen="$2" cikti kod
  cikti=$(bash "$BETIK" "$3" 2>&1); kod=$?
  if [ "$kod" -eq "$beklenen" ]; then
    gecen=$((gecen + 1)); printf 'PASS %s\n' "$ad"
  else
    kalan=$((kalan + 1)); printf 'FAIL %s (beklenen %s, gelen %s)\n%s\n' "$ad" "$beklenen" "$kod" "$cikti"
  fi
}

adr() { # adr <vault> <NN> <durum> [eksik-başlık]
  local f="$1/adr/$2-karar.md" b
  mkdir -p "$1/adr"
  printf -- '---\ntitle: "ADR-%s: Karar"\ndurum: %s\nson-guncelleme: 2026-12-11\n---\n\n# ADR-%s: Karar\n\n' "$2" "$3" "$2" > "$f"
  for b in Durum Bağlam Seçenekler Karar Sonuçlar; do
    [ "$b" = "${4:-}" ] || printf '## %s\n\nmetin\n\n' "$b" >> "$f"
  done
}

indeks() { # indeks <vault> <NN|durum>... : 00-index.md'de verilen sırayla satırlar
  local v="$1" s; shift
  printf '# İndeks\n\n| No | Doküman | Ne | Durum |\n| --- | --- | --- | --- |\n' > "$v/00-index.md"
  for s in "$@"; do
    printf '| - | [ADR-%s: Karar](adr/%s-karar.md) | ne | %s |\n' "${s%%|*}" "${s%%|*}" "${s#*|}" >> "$v/00-index.md"
  done
}

saglam() { # iki ADR, indeks tutarlı
  local v; v=$(mktemp -d)
  mkdir -p "$v/adr"; printf -- '---\ntitle: ADR Şablonu\ndurum: Şablon\n---\n' > "$v/adr/00-adr-template.md"
  adr "$v" 01 "Kabul edildi"; adr "$v" 02 "Yerini ADR-03 aldı"; adr "$v" 03 "Önerildi"
  indeks "$v" "01|Kabul edildi" "02|Yerini ADR-03 aldı" "03|Önerildi"
  printf '%s' "$v"
}

v=$(saglam); bekle "tutarlı ADR'lar geçer" 0 "$v"

v=$(saglam); adr "$v" 02 "Önerildi (taslak)"; indeks "$v" "01|Kabul edildi" "02|Önerildi (taslak)" "03|Önerildi"
bekle "şablon dışı durum reddedilir" 1 "$v"

v=$(saglam); indeks "$v" "01|Kabul edildi" "02|Önerildi" "03|Önerildi"
bekle "indeksteki durum dosyadakinden farklıysa reddedilir" 1 "$v"

v=$(saglam); adr "$v" 05 "Önerildi"; indeks "$v" "01|Kabul edildi" "02|Yerini ADR-03 aldı" "03|Önerildi" "05|Önerildi"
bekle "numara boşluğu (04 yok) reddedilir" 1 "$v"

v=$(saglam); adr "$v" 05 "Önerildi"; indeks "$v" "01|Kabul edildi" "02|Yerini ADR-03 aldı" "03|Önerildi" "05|Önerildi"
printf '\nADR-04 ayrıldı, yazılmadı.\n' >> "$v/00-index.md"
bekle "indekste gerekçesi yazılan boşluk kabul edilir" 0 "$v"

v=$(saglam); indeks "$v" "01|Kabul edildi" "03|Önerildi" "02|Yerini ADR-03 aldı"
bekle "indeks numara sırasında değilse reddedilir" 1 "$v"

v=$(saglam); indeks "$v" "01|Kabul edildi" "02|Yerini ADR-03 aldı"
bekle "indekste olmayan ADR reddedilir" 1 "$v"

v=$(saglam); adr "$v" 03 "Önerildi" "Seçenekler"
bekle "şablondaki başlık eksikse reddedilir" 1 "$v"

v=$(saglam); sed -i 's/^# ADR-03: Karar/# ADR-03: Başka/' "$v/adr/03-karar.md"
bekle "title ile H1 farklıysa reddedilir" 1 "$v"

v=$(saglam); indeks "$v" "01|Kabul edildi" "02|Yerini ADR-03 aldı" "03|Önerildi" "04|Önerildi"
bekle "indekste olup dosyası olmayan ADR reddedilir" 1 "$v"

v=$(saglam); sed -i 's/$/\r/' "$v/adr/01-karar.md" "$v/00-index.md"
bekle "CRLF satır sonlu tutarlı ADR'lar geçer" 0 "$v"

printf '\n%s geçti, %s kaldı\n' "$gecen" "$kalan"
[ "$kalan" -eq 0 ]
