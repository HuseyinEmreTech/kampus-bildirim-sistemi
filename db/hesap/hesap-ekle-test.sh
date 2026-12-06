#!/usr/bin/env bash
# db/hesap/hesap-ekle.sql sınaması (#167, #203 incelemesi, 24 Kasım):
# hesap açma başarısız olduğunda parola ve parola özeti (bcrypt) ne ekrana ne de
# veritabanı günlüğüne düşmemeli.
#
# Geçici bir PostgreSQL açar, V1-V5 migration'larını uygular, betiği başarılı ve başarısız
# senaryolarla koşar, sonra geçici sunucuyu siler. İki kip:
#   Docker (varsayılan): postgres:16-alpine konteyneri; Docker motoru çalışıyor olmalı.
#   Yerel: HESAP_TEST_PG_BIN=<PostgreSQL bin klasörü> verilirse, kurulu PostgreSQL programlarıyla
#          geçici bir klasörde ve ayrı portta (HESAP_TEST_PORT, varsayılan 55432) bir sunucu açılır.
#          Var olan PostgreSQL sunucusuna ve verisine dokunulmaz.
#
# Kullanım:
#   bash db/hesap/hesap-ekle-test.sh
#   HESAP_TEST_PG_BIN="/c/Program Files/PostgreSQL/18/bin" bash db/hesap/hesap-ekle-test.sh
set -u

cd "$(dirname "$0")/../.."
depo="$PWD"

IMAJ="docker.io/library/postgres:16-alpine"
KONTEYNER="hesap-ekle-test-$$"
YONETICI="campus"
VERITABANI="campus"
PORT="${HESAP_TEST_PORT:-55432}"
# Günlükte aranacak parola; gerçek bir parola değil, yalnızca sınama için.
PAROLA_DEGERI="Sinama-Parolasi-2026"
PG_BIN="${HESAP_TEST_PG_BIN:-}"

basarisiz=0
gecici=""

temizle() {
  if [ -n "$PG_BIN" ]; then
    [ -n "$gecici" ] && "$PG_BIN/pg_ctl" -D "$gecici/veri" stop -m immediate >/dev/null 2>&1
    [ -n "$gecici" ] && rm -rf "$gecici"
  else
    docker rm -f "$KONTEYNER" >/dev/null 2>&1
  fi
}
trap temizle EXIT

# psql_calistir <psql argümanları...>: standart girdi betiktir; PAROLA ortamdan geçer.
psql_calistir() {
  if [ -n "$PG_BIN" ]; then
    "$PG_BIN/psql" -h 127.0.0.1 -p "$PORT" -U "$YONETICI" -d "$VERITABANI" "$@"
  else
    docker exec -i -e PAROLA "$KONTEYNER" psql -U "$YONETICI" -d "$VERITABANI" "$@"
  fi
}

sunucu_gunlugu() {
  if [ -n "$PG_BIN" ]; then cat "$gecici/sunucu.log"; else docker logs "$KONTEYNER" 2>&1; fi
}

sunucuyu_ac() {
  if [ -n "$PG_BIN" ]; then
    gecici="$(mktemp -d)"
    local veri_yolu
    veri_yolu="$(cygpath -w "$gecici/veri" 2>/dev/null || printf '%s' "$gecici/veri")"
    "$PG_BIN/initdb" -D "$veri_yolu" -U "$YONETICI" --auth=trust -E UTF8 --locale=C >/dev/null \
      || { echo "initdb başarısız"; exit 2; }
    "$PG_BIN/pg_ctl" -D "$veri_yolu" -w -l "$(cygpath -w "$gecici/sunucu.log" 2>/dev/null || printf '%s' "$gecici/sunucu.log")" \
      -o "-p $PORT -c listen_addresses=127.0.0.1" start >/dev/null || { echo "Sunucu açılamadı"; exit 2; }
    "$PG_BIN/createdb" -h 127.0.0.1 -p "$PORT" -U "$YONETICI" "$VERITABANI" || exit 2
  else
    docker run -d --name "$KONTEYNER" -e POSTGRES_PASSWORD=sinama -e POSTGRES_USER="$YONETICI" \
      -e POSTGRES_DB="$VERITABANI" "$IMAJ" >/dev/null || { echo "Konteyner açılamadı (Docker çalışıyor mu? ya da HESAP_TEST_PG_BIN ver)"; exit 2; }
    # İlk kurulumda geçici sunucu önce yalnızca soket dinler; TCP açılana kadar bekle.
    for _ in $(seq 1 60); do
      docker exec "$KONTEYNER" pg_isready -h 127.0.0.1 -U "$YONETICI" -d "$VERITABANI" >/dev/null 2>&1 && break
      sleep 1
    done
  fi
}

sunucuyu_ac

for migration in $(ls db/migrations/V*__*.sql | sort -V); do
  psql_calistir -q -v ON_ERROR_STOP=1 < "$migration" >/dev/null \
    || { echo "Migration uygulanamadı: $migration"; exit 2; }
done

etiket=""
sonuc() { printf '  ✗ %s: %s\n' "$etiket" "$1"; basarisiz=$((basarisiz + 1)); }

# hesap_ekle <beklenen: ok|hata> <ad> <eposta> <rol> <parola>
hesap_ekle() {
  local beklenen="$1" ad="$2" eposta="$3" rol="$4" parola="$5" cikti kod
  cikti="$(PAROLA="$parola" psql_calistir -v ad="$ad" -v eposta="$eposta" -v rol="$rol" < "${HESAP_TEST_SQL:-$depo/db/hesap/hesap-ekle.sql}" 2>&1)"
  kod=$?
  if [ "$beklenen" = ok ] && [ "$kod" -ne 0 ]; then
    sonuc "Başarılı hesap açılmadı (çıkış kodu $kod): $cikti"
    return
  fi
  if [ "$beklenen" = hata ] && [ "$kod" -eq 0 ]; then
    sonuc "Geçersiz girdi kabul edildi: $ad / $eposta / $rol"
    return
  fi
  # Ekrana basılan çıktıda parola ya da bcrypt özeti olmamalı.
  if printf '%s' "$cikti" | grep -Eq "$PAROLA_DEGERI|\\\$2[aby]\\\$"; then
    sonuc "Ekrana parola ya da parola özeti basıldı"
    return
  fi
  printf '  ✓ %s\n' "$etiket"
}

echo "Hesap açma senaryoları:"
etiket="güçlü parolayla hesap açılıyor"
hesap_ekle ok "Zeynep Demir" "Zeynep@Kampus.edu.tr" Staff "$PAROLA_DEGERI"
etiket="aynı e-posta ikinci kez (büyük/küçük harf farklı)"
hesap_ekle hata "Baska Kisi" "zeynep@kampus.edu.tr" Student "$PAROLA_DEGERI"
etiket="ad 3 karakterden kısa"
hesap_ekle hata "Al" "ali@kampus.edu.tr" Student "$PAROLA_DEGERI"
etiket="e-posta biçimi bozuk"
hesap_ekle hata "Ayse Kaya" "bozuk-eposta" Student "$PAROLA_DEGERI"
etiket="rol geçersiz"
hesap_ekle hata "Ayse Kaya" "ayse@kampus.edu.tr" Admin "$PAROLA_DEGERI"
etiket="parola 10 karakterden kısa"
hesap_ekle hata "Ayse Kaya" "ayse@kampus.edu.tr" Student "kisa"

echo "Veritabanı günlüğü:"
gunluk="$(sunucu_gunlugu)"
if printf '%s' "$gunluk" | grep -Eq "$PAROLA_DEGERI|\\\$2[aby]\\\$"; then
  echo "  ✗ Günlükte parola ya da parola özeti var:"
  printf '%s\n' "$gunluk" | grep -E "$PAROLA_DEGERI|\\\$2[aby]\\\$" | head -3 | sed 's/^/      /'
  basarisiz=$((basarisiz + 1))
else
  echo "  ✓ Günlükte parola ve parola özeti yok"
fi

echo "Kayıtlı hesap:"
sayi="$(psql_calistir -At -c "SELECT count(*) FROM users WHERE email = 'zeynep@kampus.edu.tr'")"
if [ "$sayi" = 1 ]; then
  echo "  ✓ Başarılı hesap küçük harfli e-postayla tek satır"
else
  echo "  ✗ Beklenen 1 satır, bulunan: $sayi"
  basarisiz=$((basarisiz + 1))
fi

echo
if [ "$basarisiz" -gt 0 ]; then
  echo "Sonuç: $basarisiz kontrol başarısız."
  exit 1
fi
echo "Sonuç: hepsi geçti."
