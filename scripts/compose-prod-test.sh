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
    CAMPUS_SW_LAT=36.5840 CAMPUS_SW_LNG=36.1715 CAMPUS_NE_LAT=36.5900 CAMPUS_NE_LNG=36.1770 \
    JWT_ACCESS_SECRET=sinama-erisim-sirri-en-az-otuz-iki-karakter \
    JWT_REFRESH_SECRET=sinama-yenileme-sirri-en-az-otuz-iki-karakter \
    docker compose -f compose.prod.yaml --profile https config 2>&1
}

yapilandirma_metni="$(yapilandirma)"
echo "compose.prod.yaml güvenlik ayarları"

# Caddy'nin ağdaki sabit adresi (ipv4_address:) ve sunucunun güvendiği proxy (TRUSTED_PROXIES:).
caddy_ip="$(printf '%s\n' "$yapilandirma_metni" | sed -n '/^  caddy:/,/^  [a-z]*:$/p' | sed -n 's/^ *ipv4_address: *//p' | head -1)"
guvenilen="$(printf '%s\n' "$yapilandirma_metni" | sed -n 's/^ *TRUSTED_PROXIES: *//p' | head -1 | tr -d '"')"

# default ağının otomatik adres aralığı (ip_range:). Verilmezse Docker tüm alt ağı dağıtır ve
# Caddy'den önce açılan bir konteyner Caddy'nin sabit adresini alabilir (#295).
# Yalnız default ağının bloğundan okunur; başka ağdaki ip_range yanlış aralık verir.
otomatik_aralik="$(printf '%s\n' "$yapilandirma_metni" | sed -n '/^  default:/,/^[a-z]/p' | sed -n 's/^ *ip_range: *//p' | head -1)"

# Giriş sınırı .env'den ayarlanabilmeli; verilmezse sunucunun varsayılanı (5) geçerli (#389).
giris_siniri_ayarlanabilir() {
  printf '%s\n' "$yapilandirma_metni" | grep -Eq '^ *LOGIN_RATE_LIMIT_PER_MINUTE: *"?5"?$' &&
    env -u SUNUCU_ADRESI -u TRUSTED_PROXIES -u ALAN_ADI LOGIN_RATE_LIMIT_PER_MINUTE=30 \
      POSTGRES_PASSWORD=x APP_DB_PASSWORD=x \
      CAMPUS_SW_LAT=1 CAMPUS_SW_LNG=1 CAMPUS_NE_LAT=2 CAMPUS_NE_LNG=2 \
      JWT_ACCESS_SECRET=sinama-erisim-sirri-en-az-otuz-iki-karakter \
      JWT_REFRESH_SECRET=sinama-yenileme-sirri-en-az-otuz-iki-karakter \
      docker compose -f compose.prod.yaml config 2>&1 | grep -Eq '^ *LOGIN_RATE_LIMIT_PER_MINUTE: *"?30"?$'
}

caddy_sabit_ip_var() { [ -n "$caddy_ip" ]; }
caddy_ip_otomatik_araligin_disinda() {
  [ -n "$caddy_ip" ] && [ -n "$otomatik_aralik" ] &&
    python3 -c 'import ipaddress, sys; sys.exit(ipaddress.ip_address(sys.argv[1]) in ipaddress.ip_network(sys.argv[2]))' \
      "$caddy_ip" "$otomatik_aralik"
}
sunucu_caddyye_guveniyor() { [ -n "$guvenilen" ] && [ "$guvenilen" = "$caddy_ip" ]; }
sunucu_portu_yerel() {
  printf '%s\n' "$yapilandirma_metni" | sed -n '/^  server:/,/^  [a-z]*:$/p' | grep -Eq 'host_ip: *(127\.0\.0\.1|"127\.0\.0\.1")'
}
veritabani_portu_kapali() {
  ! printf '%s\n' "$yapilandirma_metni" | sed -n '/^  db:/,/^  [a-z]*:$/p' | grep -q 'published:'
}

# SELinux açık sistemlerde (Fedora, RHEL) etiketsiz bind mount konteynerden okunamaz:
# veritabanı `Permission denied` ile açılmaz (24 Kasım canlı testi). `:ro,z` etiketi koyar.
# Docker'da SELinux kapalıysa `z` etkisizdir.
bind_mountlar_selinux_etiketli() {
  local dosya eksik=0 satir
  for dosya in compose.yaml compose.prod.yaml; do
    while IFS= read -r satir; do
      case "$satir" in
        *:ro,z*) ;;
        *) printf '    etiketsiz (%s): %s\n' "$dosya" "$satir"; eksik=1 ;;
      esac
    done < <(grep -E '^ *- \./[^ ]+:/[^ ]+:ro' "$dosya")
  done
  [ "$eksik" -eq 0 ]
}

# Servis bloğu (image: ya da build: taşıyan) yanlış üst anahtarın altına düşerse compose
# dosyayı reddeder; #207'de "main'i birleştir" commit'i bloğu sessizce networks: altına taşıdı.
servisler_services_altinda() {
  local dosya hata=0
  for dosya in compose.yaml compose.prod.yaml; do
    awk -v d="$dosya" '
      /^[a-z]/ { ust = $1 }
      /^  [a-z][a-z0-9_-]*:$/ { blok = $1 }
      /^    (image|build):/ && ust != "services:" { printf "    %s: %s %s altında\n", d, blok, ust; h = 1 }
      END { exit h }
    ' "$dosya" || hata=1
  done
  [ "$hata" -eq 0 ]
}

kontrol "Caddy ağda sabit bir IP alıyor (ipv4_address)" caddy_sabit_ip_var
kontrol "Caddy'nin sabit IP'si otomatik dağıtılan aralığın (ip_range) dışında" caddy_ip_otomatik_araligin_disinda
kontrol "Sunucunun TRUSTED_PROXIES değeri Caddy'nin IP'si (herkes tek IP görünmez)" sunucu_caddyye_guveniyor
kontrol "8080 varsayılan olarak yalnızca 127.0.0.1'e açık (SUNUCU_ADRESI verilmese de)" sunucu_portu_yerel
kontrol "Veritabanı portu dışarıya açık değil" veritabani_portu_kapali
kontrol "Bind mount'lar SELinux için etiketli (:ro,z)" bind_mountlar_selinux_etiketli
kontrol "Giriş sınırı .env'den ayarlanabilir, varsayılan 5 (LOGIN_RATE_LIMIT_PER_MINUTE)" giris_siniri_ayarlanabilir
kontrol "Her servis bloğu services: altında" servisler_services_altinda

echo
if [ "$basarisiz" -gt 0 ]; then
  echo "Sonuç: $basarisiz kontrol başarısız."
  exit 1
fi
echo "Sonuç: hepsi geçti."
