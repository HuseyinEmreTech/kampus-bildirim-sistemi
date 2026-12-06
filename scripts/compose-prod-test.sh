#!/usr/bin/env bash
# compose.prod.yaml'ın güvenlik ayarlarını sınar (#167, #203 incelemesi, 24-26 Kasım).
# Yalnızca `docker compose config` kullanır: konteyner açmaz, Docker motoru çalışmasa da koşar.
#
# Kullanım: bash scripts/compose-prod-test.sh
set -u

cd "$(dirname "$0")/.."

basarisiz=0
kontrol() { # kontrol "ad" komut...
  local ad="$1"
  shift
  if "$@"; then
    printf '  ✓ %s\n' "$ad"
  else
    printf '  ✗ %s\n' "$ad"
    basarisiz=$((basarisiz + 1))
  fi
}

# Zorunlu değişkenler sahte değerlerle verilir; ne SUNUCU_ADRESI ne TRUSTED_PROXIES verilir:
# varsayılanlar güvenli olmalı.
yapilandirma() {
  env -u SUNUCU_ADRESI -u TRUSTED_PROXIES -u ALAN_ADI \
    POSTGRES_PASSWORD=sinama-yonetici APP_DB_PASSWORD=sinama-uygulama \
    JWT_ACCESS_SECRET=sinama-erisim-sirri-en-az-otuz-iki-karakter \
    JWT_REFRESH_SECRET=sinama-yenileme-sirri-en-az-otuz-iki-karakter \
    docker compose -f compose.prod.yaml --profile https config 2>&1
}

yapilandirma_metni="$(yapilandirma)"
echo "compose.prod.yaml güvenlik ayarları"

# Caddy'nin ağdaki sabit adresi (ipv4_address:) ve sunucunun güvendiği proxy (TRUSTED_PROXIES:).
caddy_ip="$(printf '%s\n' "$yapilandirma_metni" | sed -n '/^  caddy:/,/^  [a-z]*:$/p' | sed -n 's/^ *ipv4_address: *//p' | head -1)"
guvenilen="$(printf '%s\n' "$yapilandirma_metni" | sed -n 's/^ *TRUSTED_PROXIES: *//p' | head -1 | tr -d '"')"

caddy_sabit_ip_var() { [ -n "$caddy_ip" ]; }
sunucu_caddyye_guveniyor() { [ -n "$guvenilen" ] && [ "$guvenilen" = "$caddy_ip" ]; }
sunucu_portu_yerel() {
  printf '%s\n' "$yapilandirma_metni" | sed -n '/^  server:/,/^  [a-z]*:$/p' | grep -Eq 'host_ip: *(127\.0\.0\.1|"127\.0\.0\.1")'
}
veritabani_portu_kapali() {
  ! printf '%s\n' "$yapilandirma_metni" | sed -n '/^  db:/,/^  [a-z]*:$/p' | grep -q 'published:'
}

kontrol "Caddy ağda sabit bir IP alıyor (ipv4_address)" caddy_sabit_ip_var
kontrol "Sunucunun TRUSTED_PROXIES değeri Caddy'nin IP'si (herkes tek IP görünmez)" sunucu_caddyye_guveniyor
kontrol "8080 varsayılan olarak yalnızca 127.0.0.1'e açık (SUNUCU_ADRESI verilmese de)" sunucu_portu_yerel
kontrol "Veritabanı portu dışarıya açık değil" veritabani_portu_kapali

echo
if [ "$basarisiz" -gt 0 ]; then
  echo "Sonuç: $basarisiz kontrol başarısız."
  exit 1
fi
echo "Sonuç: hepsi geçti."
