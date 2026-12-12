#!/usr/bin/env bash
# Canlı ortamı origin/main'in son hâline getirir (#325, ADR-10).
# GitHub Actions "Canlıya dağıtım" işi SSH ile çağırır; sunucudaki authorized_keys satırındaki
# command= yalnız bu betiği çalıştırır, anahtar kabuk açamaz.
#
# Kullanım (sunucuda): bash /opt/kampus-bildirim-sistemi/scripts/canli-guncelle.sh
# shortcut: geri alma otomatik değil; sağlık geçmezse iş kırmızı biter, lider elle önceki sürüme döner.
set -euo pipefail

dizin="${CANLI_DIZIN:-/opt/kampus-bildirim-sistemi}"
proje="${CANLI_PROJE:-campus-canli}"
saglik_url="${CANLI_SAGLIK_URL:-https://194-62-52-90.sslip.io/health}"
saglik_deneme="${CANLI_SAGLIK_DENEME:-30}"
saglik_bekleme="${CANLI_SAGLIK_BEKLEME:-2}"
kilit="${CANLI_KILIT:-/run/campus-canli-guncelle.lock}"

# Aynı anda iki dağıtım çalışmasın.
exec 9>"$kilit"
if ! flock -n 9; then
  echo "Başka bir güncelleme sürüyor; çıkılıyor." >&2
  exit 1
fi

cd "$dizin"
git fetch --quiet origin main
# Yalnız ileri sarma: sunucuda yerel commit varsa durur, compose'a dokunmaz.
git merge --ff-only --quiet origin/main
echo "Sürüm: $(git log --oneline -1)"

docker compose -p "$proje" -f compose.prod.yaml --profile https --profile servisler up -d --build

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
docker compose -p "$proje" -f compose.prod.yaml --profile https --profile servisler ps >&2
exit 1
