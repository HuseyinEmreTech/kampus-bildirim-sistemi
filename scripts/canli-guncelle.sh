#!/usr/bin/env bash
# Canlı ortamı CI'ı yeşil biten main commit'ine getirir (#325, ADR-10).
# GitHub Actions "Canlıya dağıtım" işi SSH ile çağırır; sunucudaki authorized_keys satırındaki
# command= yalnız bu betiği çalıştırır, anahtar kabuk açamaz. İstemcinin gönderdiği komut
# (dağıtılacak 40 karakterlik SHA) sshd tarafından SSH_ORIGINAL_COMMAND'a konur.
#
# Kullanım (sunucuda): bash /opt/kampus-bildirim-sistemi/scripts/canli-guncelle.sh <sha>
# shortcut: geri alma otomatik değil; sağlık geçmezse iş kırmızı biter, lider elle önceki sürüme döner.
set -euo pipefail

dizin="${CANLI_DIZIN:-/opt/kampus-bildirim-sistemi}"
proje="${CANLI_PROJE:-campus-canli}"
saglik_url="${CANLI_SAGLIK_URL:-https://194-62-52-90.sslip.io/health}"
saglik_deneme="${CANLI_SAGLIK_DENEME:-30}"
saglik_bekleme="${CANLI_SAGLIK_BEKLEME:-2}"
kilit="${CANLI_KILIT:-/run/campus-canli-guncelle.lock}"
compose=(docker compose -p "$proje" -f compose.prod.yaml --profile https --profile servisler)

# SSH'tan gelen metin güvenilmez: yalnız tam SHA kabul edilir, başka hiçbir şey çalıştırılmaz.
surum="${SSH_ORIGINAL_COMMAND:-${1:-}}"
if [[ ! "$surum" =~ ^[0-9a-f]{40}$ ]]; then
  echo "Dağıtılacak sürüm 40 karakterlik commit SHA'sı olmalı." >&2
  exit 1
fi

# Aynı anda iki dağıtım çalışmasın.
exec 9>"$kilit"
if ! flock -n 9; then
  echo "Başka bir güncelleme sürüyor; çıkılıyor." >&2
  exit 1
fi

cd "$dizin"
git fetch --quiet origin main
# Yalnız main'e girmiş commit kurulur; o andaki main'in ucu değil (CI'ı geçen sürüm).
if ! git merge-base --is-ancestor "$surum" origin/main; then
  echo "$surum main'de değil; kurulmadı." >&2
  exit 1
fi
eski="$(git rev-parse HEAD)"
# Yalnız ileri sarma: sunucuda yerel commit varsa durur, compose'a dokunmaz. Daha yeni bir
# sürüm zaten kuruluysa "zaten güncel" der, geri dönmez.
git merge --ff-only --quiet "$surum"
echo "Sürüm: $(git log --oneline -1)"

"${compose[@]}" up -d --build
# Caddyfile tek dosya olarak bağlı: git dosyayı yenisiyle değiştirince konteyner eskisini görür.
if ! git diff --quiet "$eski" HEAD -- Caddyfile; then
  "${compose[@]}" restart caddy
fi

for _ in $(seq "$saglik_deneme"); do
  if curl -fsS --max-time 5 "$saglik_url" > /dev/null; then
    echo "Sağlık denetimi geçti: $saglik_url"
    # Eski derlemelerden kalan etiketsiz imajlar diski doldurmasın.
    docker image prune -f > /dev/null
    exit 0
  fi
  sleep "$saglik_bekleme"
done

echo "Sağlık denetimi geçmedi: $saglik_url" >&2
"${compose[@]}" ps >&2
exit 1
