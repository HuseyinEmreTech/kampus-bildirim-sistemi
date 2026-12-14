#!/usr/bin/env bash
# db/bina/binalar.sql sınaması (#345):
# Geçici bir PostgreSQL açar, V1-V5 migration'larını uygular, bina SQL'ini
# iki kez yükler ve buildings tablosunda tam 5 satır olduğunu denetler.
#
# Kullanım:
#   bash db/bina/binalar-test.sh
#   HESAP_TEST_PG_BIN="/c/Program Files/PostgreSQL/18/bin" bash db/bina/binalar-test.sh
set -u

cd "$(dirname "$0")/../.."
depo="$PWD"

IMAJ="docker.io/library/postgres:16-alpine"
KONTEYNER="binalar-test-$$"
YONETICI="campus"
VERITABANI="campus"
PORT="${BINA_TEST_PORT:-55433}"
PG_BIN="${HESAP_TEST_PG_BIN:-}"
SQL_DOSYASI="$depo/db/bina/binalar.sql"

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

psql_calistir() {
  if [ -n "$PG_BIN" ]; then
    "$PG_BIN/psql" -h 127.0.0.1 -p "$PORT" -U "$YONETICI" -d "$VERITABANI" "$@"
  else
    docker exec -i "$KONTEYNER" psql -U "$YONETICI" -d "$VERITABANI" "$@"
  fi
}

sunucuyu_ac() {
  if [ -n "$PG_BIN" ]; then
    gecici="$(mktemp -d)"
    local veri_yolu
    veri_yolu="$(cygpath -w "$gecici/veri" 2>/dev/null || printf '%s' "$gecici/veri")"
    "$PG_BIN/initdb" -D "$veri_yolu" -U "$YONETICI" --auth=trust -E UTF8 --locale=C >/dev/null \
      || { echo "initdb başarısız"; exit 2; }
    "$PG_BIN/pg_ctl" -D "$veri_yolu" -w -l "$(cygpath -w "$gecici/sunucu.log" 2>/dev/null || printf '%s' "$gecici/sunucu.log")" \
      -o "-p $PORT -c listen_addresses=127.0.0.1" start >/dev/null \
      || { echo "Sunucu açılamadı"; exit 2; }
    "$PG_BIN/createdb" -h 127.0.0.1 -p "$PORT" -U "$YONETICI" "$VERITABANI" || exit 2
  else
    docker run -d --name "$KONTEYNER" -e POSTGRES_PASSWORD=sinama -e POSTGRES_USER="$YONETICI" \
      -e POSTGRES_DB="$VERITABANI" "$IMAJ" >/dev/null \
      || { echo "Konteyner açılamadı (Docker çalışıyor mu? ya da HESAP_TEST_PG_BIN ver)"; exit 2; }
    for _ in $(seq 1 60); do
      docker exec "$KONTEYNER" pg_isready -h 127.0.0.1 -U "$YONETICI" -d "$VERITABANI" >/dev/null 2>&1 && break
      sleep 1
    done
  fi
}

if [ ! -f "$SQL_DOSYASI" ]; then
  echo "Bina SQL dosyası yok: $SQL_DOSYASI"
  exit 1
fi

sunucuyu_ac

for migration in $(ls db/migrations/V*__*.sql | sort -V); do
  psql_calistir -q -v ON_ERROR_STOP=1 < "$migration" >/dev/null \
    || { echo "Migration uygulanamadı: $migration"; exit 2; }
done

psql_calistir -q -v ON_ERROR_STOP=1 < "$SQL_DOSYASI" >/dev/null \
  || { echo "Bina SQL'i ilk yüklemede başarısız"; exit 2; }
psql_calistir -q -v ON_ERROR_STOP=1 < "$SQL_DOSYASI" >/dev/null \
  || { echo "Bina SQL'i ikinci yüklemede başarısız"; exit 2; }

sayi="$(psql_calistir -At -c "SELECT count(*) FROM buildings")"
if [ "$sayi" = 5 ]; then
  echo "Sonuç: buildings tablosunda 5 satır."
else
  echo "Sonuç: buildings tablosunda beklenen 5, bulunan $sayi satır."
  exit 1
fi
