#!/usr/bin/env bash
# compose.prod.yaml'daki C# istatistik servisinin ayarlarını sınar (#168, ADR-04).
# Caddyfile istatistik yolunun aynı servise yönlendiğini de denetler (#340).
# Yalnızca `docker compose config` kullanır: konteyner açmaz, Docker motoru çalışmasa da koşar.
#
# Kullanım: bash scripts/compose-servisler-test.sh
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

# Değişkenler sahte değerlerle verilir (kökte .env varsa onun yerine bunlar geçer); istatistik
# portu verilmez: varsayılan güvenli olmalı.
yapilandirma() { # yapilandirma [compose seçenekleri...]
  env -u ISTATISTIK_PORT -u SUNUCU_ADRESI \
    POSTGRES_DB=campus APP_DB_USER=campus_app \
    POSTGRES_PASSWORD=sinama-yonetici APP_DB_PASSWORD=sinama-uygulama \
    JWT_ACCESS_SECRET=sinama-erisim-sirri-en-az-otuz-iki-karakter \
    JWT_REFRESH_SECRET=sinama-yenileme-sirri-en-az-otuz-iki-karakter \
    CAMPUS_SW_LAT=36.5840 CAMPUS_SW_LNG=36.1715 CAMPUS_NE_LAT=36.5900 CAMPUS_NE_LNG=36.1770 \
    docker compose -f compose.prod.yaml "$@" config 2>&1
}

profilsiz="$(yapilandirma)"
profilli="$(yapilandirma --profile servisler)"

# Bir servisin bloğu: "  ad:" satırından bir sonraki servise kadar.
blok() { printf '%s\n' "$1" | sed -n "/^  $2:\$/,/^  [a-z-]*:\$/p"; }
istatistik="$(blok "$profilli" rapor-istatistik)"
sunucu="$(blok "$profilli" server)"
veritabani="$(blok "$profilli" db)"

# Bir servis bloğunun bağlandığı ağ adları (her satırda bir ad).
aglar() { printf '%s\n' "$1" | sed -n '/^    networks:$/,/^    [a-z_]*:/p' | sed -n 's/^      \([a-z_-]*\):.*/\1/p'; }

servis_profille_aciliyor() { [ -n "$istatistik" ]; }
servis_profilsiz_acilmiyor() { [ -z "$(blok "$profilsiz" rapor-istatistik)" ]; }
sunucu_servise_bagli_degil() {
  [ -n "$sunucu" ] && ! printf '%s\n' "$sunucu" | grep -q 'rapor-istatistik'
}
kisitli_hesapla_baglaniyor() {
  printf '%s\n' "$istatistik" | grep -Eq 'DATABASE_URL: *"?postgres://campus_app:sinama-uygulama@db:5432/'
}
ayni_erisim_sirri() {
  printf '%s\n' "$istatistik" | grep -Eq 'JWT_ACCESS_SECRET: *"?sinama-erisim-sirri-en-az-otuz-iki-karakter'
}
veritabaniyla_ayni_agda() {
  local ortak
  ortak="$(comm -12 <(aglar "$istatistik" | sort) <(aglar "$veritabani" | sort))"
  [ -n "$ortak" ]
}
portu_yerel() {
  printf '%s\n' "$istatistik" | grep -Eq 'host_ip: *(127\.0\.0\.1|"127\.0\.0\.1")'
}

# Hedef başka bir blokta veya yorumda bulunsa da yalnız stats bloğu geçerli sayılır.
istatistik_yonlendirmesi() {
  sed -nE '/^[[:space:]]*handle[[:space:]]+\/api\/stats\/\*[[:space:]]+\{[[:space:]]*$/,/^[[:space:]]*\}[[:space:]]*$/p' Caddyfile |
    grep -Eq '^[[:space:]]*reverse_proxy[[:space:]]+rapor-istatistik:8080[[:space:]]*$'
}

# Web istemcisini sunan son (yolsuz) handle bloğu; yorum satırları sayılmaz (#363).
web_blogu() {
  sed -nE '/^[[:space:]]*handle[[:space:]]*\{[[:space:]]*$/,/^[[:space:]]*\}[[:space:]]*$/p' Caddyfile |
    grep -Ev '^[[:space:]]*#'
}

# Bütün yanıtlara uygulanan üstteki header bloğu; yorum satırları sayılmaz (#363).
genel_header_blogu() {
  sed -nE '/^[[:space:]]*header[[:space:]]*\{[[:space:]]*$/,/^[[:space:]]*\}[[:space:]]*$/p' Caddyfile |
    grep -Ev '^[[:space:]]*#'
}

# Mozilla Observatory: web sayfalarında CSP yoksa -25 puan. Fotoğraflar blob: adresiyle gösterilir.
web_csp_basligi() {
  local satir
  satir=$(web_blogu | grep -E '^[[:space:]]*header[[:space:]]+Content-Security-Policy[[:space:]]') || return 1
  grep -q "default-src 'self'" <<<"$satir" && grep -q "img-src 'self' blob: data:" <<<"$satir"
}

referrer_policy_basligi() {
  genel_header_blogu | grep -Eq '^[[:space:]]*\??Referrer-Policy[[:space:]]+"[a-z-]+"[[:space:]]*$'
}

echo "Caddyfile web güvenlik başlıkları (#363)"
kontrol "Web handle bloğunda default-src 'self' ve img-src 'self' blob: data: içeren CSP var" web_csp_basligi
kontrol "Genel header bloğunda Referrer-Policy var" referrer_policy_basligi
echo

echo "compose.prod.yaml C# istatistik servisi (rapor-istatistik)"
kontrol "--profile servisler ile servis açılıyor" servis_profille_aciliyor
kontrol "Profil verilmeden servis açılmıyor (çekirdek tek başına çalışır)" servis_profilsiz_acilmiyor
kontrol "Sunucu servise bağlı değil (servis kapalıyken çekirdek etkilenmez)" sunucu_servise_bagli_degil
kontrol "Veritabanına yönetici değil kısıtlı uygulama hesabıyla bağlanıyor" kisitli_hesapla_baglaniyor
kontrol "Veritabanıyla aynı ağda (db:5432 çözülebiliyor)" veritabaniyla_ayni_agda
kontrol "Çekirdekle aynı erişim belirteci sırrını kullanıyor" ayni_erisim_sirri
kontrol "Port varsayılan olarak yalnızca 127.0.0.1'e açık" portu_yerel
kontrol "Caddy /api/stats/* yolunu rapor-istatistik:8080 servisine yönlendiriyor" istatistik_yonlendirmesi

echo
if [ "$basarisiz" -gt 0 ]; then
  echo "Sonuç: $basarisiz kontrol başarısız."
  exit 1
fi
echo "Sonuç: hepsi geçti."
