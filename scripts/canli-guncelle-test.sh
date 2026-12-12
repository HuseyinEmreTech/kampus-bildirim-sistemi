#!/usr/bin/env bash
# scripts/canli-guncelle.sh'ı sınar (#325). Gerçek git depoları kullanır; docker ve curl
# PATH'e konan sahte komutlardır, çağrıları dosyaya yazarlar. Sunucuya ya da Docker'a dokunmaz.
#
# Kullanım: bash scripts/canli-guncelle-test.sh
set -u

kok="$(cd "$(dirname "$0")/.." && pwd)"
betik="$kok/scripts/canli-guncelle.sh"
gecici="$(mktemp -d)"
trap 'rm -rf "$gecici"' EXIT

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

# Sahte docker ve curl: çağrıyı kaydeder; curl SAHTE_SAGLIK=kotu ise başarısız döner.
sahte="$gecici/bin"
mkdir -p "$sahte"
cat > "$sahte/docker" <<'EOF'
#!/usr/bin/env bash
echo "docker $*" >> "$CAGRILAR"
EOF
cat > "$sahte/curl" <<'EOF'
#!/usr/bin/env bash
echo "curl $*" >> "$CAGRILAR"
[ "${SAHTE_SAGLIK:-iyi}" = iyi ]
EOF
chmod +x "$sahte/docker" "$sahte/curl"

git_sessiz() { git -c user.name=sinama -c user.email=sinama@ornek.test -c init.defaultBranch=main "$@" >/dev/null 2>&1; }

# Her senaryo için: uzak (bare) depo, sunucudaki klon ve uzakta bir yeni commit.
hazirla() {
  local ad="$1"
  local dizin="$gecici/$ad"
  git_sessiz init --bare "$dizin/uzak.git"
  git_sessiz clone "$dizin/uzak.git" "$dizin/gelistirici"
  echo bir > "$dizin/gelistirici/dosya"
  git_sessiz -C "$dizin/gelistirici" add dosya
  git_sessiz -C "$dizin/gelistirici" commit -m bir
  git_sessiz -C "$dizin/gelistirici" push origin main
  git_sessiz clone "$dizin/uzak.git" "$dizin/sunucu"
  echo iki > "$dizin/gelistirici/dosya"
  git_sessiz -C "$dizin/gelistirici" commit -am iki
  git_sessiz -C "$dizin/gelistirici" push origin main
  : > "$dizin/cagrilar"
  echo "$dizin"
}

calistir() { # calistir dizin [ortam...]
  local dizin="$1"
  shift
  env PATH="$sahte:$PATH" CAGRILAR="$dizin/cagrilar" CANLI_DIZIN="$dizin/sunucu" \
    CANLI_KILIT="$dizin/kilit" CANLI_SAGLIK_URL=https://sinama.test/health \
    CANLI_SAGLIK_DENEME=2 CANLI_SAGLIK_BEKLEME=0 "$@" bash "$betik" > "$dizin/cikti" 2>&1
}

echo "canli-guncelle.sh"

# 1. Uzakta yeni sürüm var: ileri sarar, compose'u iki profille kurar, sağlık geçer.
d="$(hazirla basarili)"
calistir "$d"
kod=$?
kontrol "Yeni sürümde çıkış 0" test "$kod" -eq 0
kontrol "Sunucu klonu uzaktaki main'e ilerledi" \
  test "$(git -C "$d/sunucu" rev-parse HEAD)" = "$(git -C "$d/uzak.git" rev-parse main)"
kontrol "compose https ve servisler profilleriyle --build ile kuruldu" \
  grep -q -- "compose -p campus-canli -f compose.prod.yaml --profile https --profile servisler up -d --build" "$d/cagrilar"
kontrol "Sağlık adresi denendi" grep -q "curl .*https://sinama.test/health" "$d/cagrilar"

# 2. Sunucudaki dal ayrışmış: ileri sarılamaz, compose'a dokunulmaz.
d="$(hazirla ayrismis)"
echo yerel > "$d/sunucu/dosya"
git_sessiz -C "$d/sunucu" commit -am yerel
calistir "$d"
kod=$?
kontrol "İleri sarılamayan dalda çıkış 0 değil" test "$kod" -ne 0
kontrol "İleri sarılamayan dalda docker çağrılmadı" bash -c "! grep -q '^docker' '$d/cagrilar'"

# 3. Sağlık denetimi geçmiyor: iş kırmızı biter.
d="$(hazirla saglik)"
calistir "$d" SAHTE_SAGLIK=kotu
kod=$?
kontrol "Sağlık geçmeyince çıkış 0 değil" test "$kod" -ne 0
kontrol "Sağlık iki kez denendi" test "$(grep -c '^curl' "$d/cagrilar")" -eq 2

# 4. Başka bir güncelleme sürüyor (kilit tutuluyor): hemen çıkar, hiçbir şeye dokunmaz.
d="$(hazirla kilit)"
exec 8>"$d/kilit"
flock -n 8
calistir "$d"
kod=$?
exec 8>&-
kontrol "Kilit tutuluyken çıkış 0 değil" test "$kod" -ne 0
kontrol "Kilit tutuluyken docker çağrılmadı" bash -c "! grep -q '^docker' '$d/cagrilar'"
kontrol "Kilit tutuluyken dal ilerlemedi" \
  test "$(git -C "$d/sunucu" rev-parse HEAD)" != "$(git -C "$d/uzak.git" rev-parse main)"

echo
if [ "$basarisiz" -eq 0 ]; then
  echo "Sonuç: hepsi geçti."
else
  echo "Sonuç: $basarisiz kontrol başarısız."
  exit 1
fi
