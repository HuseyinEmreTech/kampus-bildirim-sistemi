---
title: "ADR-10: Canlıya Otomatik Dağıtım"
durum: Kabul edildi
son-guncelleme: 2026-12-21
---

# ADR-10: Canlıya Otomatik Dağıtım

← [ADR-06: Demo ve canlı ortam](06-demo-ve-canli-ortam.md) · [Geliştirme süreci](../08-development-process.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi (21 Aralık 2026, lider kararı, #389).** Metin yapay zekanın yazdığı taslaktı; karar uygulamada olduğu için kabul edildi. Taslak #325 kapsamında yazıldı.

## Bağlam

- Canlı ortam 11 Aralık'tan beri VPS'te çalışıyor ([ADR-06](06-demo-ve-canli-ortam.md)): `/opt/kampus-bildirim-sistemi`, `docker compose -p campus-canli` ve `https` ile `servisler` profilleri.
- Dağıtım elle yapılıyordu: `ssh`, `git pull`, `docker compose up --build`. Birleşen PR ile canlı arasında fark kalabiliyordu; örneğin 12 Aralık'ta C# servisi (#284) birleştikten sonra canlıya elle alındı.
- Teslime kadar her gün birkaç PR birleşiyor; demo canlı adresten yapılacak.

## Seçenekler

| Seçenek | Artı | Eksi |
| --- | --- | --- |
| Elle dağıtım (bugünkü) | Ek ayar yok | Unutulur; canlı `main`'in gerisinde kalır |
| GitHub Actions'tan SSH ile, sunucuda kısıtlı betik | Tek iş akışı, tek betik; anahtar yalnız betiği çalıştırır | Anahtar GitHub'da sır olarak durur; `main`'e giren kod canlıda derlenir |
| İmajları kayıt deposunda derleyip sunucuda çekmek (GHCR) | Sunucu derleme yapmaz | Kayıt deposu, imaj etiketleri, ek izinler; ders projesi için fazla |
| Sunucuda zamanlanmış `git pull` (cron) | GitHub'da sır yok | CI kırmızıyken de dağıtır; sonucu GitHub'da görünmez |

## Karar

**GitHub Actions'tan SSH ile, sunucuda kısıtlı betik.**

- `.github/workflows/canli.yml`, `CI` iş akışı `main`'e push sonrası **başarılı** bitince çalışır. PR'ların CI'ı ve kırmızı CI dağıtmaz. Elle yeniden dağıtım için `workflow_dispatch` da açık (yazma yetkisi gerekir). `workflow_run` her zaman `main`'deki iş akışı dosyasıyla çalıştığı için bir PR bu dosyayı değiştirerek dağıtım tetikleyemez.
- İş, `CANLI_SSH_KEY` sırrındaki anahtarla sunucuya bağlanır. Sunucunun `authorized_keys` satırı `command=` ile yalnız `scripts/canli-guncelle.sh`'ı çalıştırır; `no-pty` ve yönlendirme yasakları kabuk açmayı engeller. Sunucu kimliği iş akışında sabit (host anahtarı parmak izi).
- İş akışı sunucuya yalnız CI'ı geçen commit'in SHA'sını gönderir (`workflow_run.head_sha`; elle tetiklemede `main`'in ucu). Betik o anki `origin/main`'i değil bu commit'i kurar; aksi hâlde CI koşarken birleşen, henüz sınanmamış bir sonraki commit canlıya gidebilirdi.
- `scripts/canli-guncelle.sh`: SHA'nın 40 karakterlik commit olduğunu ve `main`'de bulunduğunu denetler (değilse hiçbir şeye dokunmaz), kilit alır (aynı anda tek dağıtım), `git merge --ff-only <sha>` (yerel commit varsa durur; daha yeni sürüm kuruluysa geri dönmez), `docker compose ... up -d --build`, `Caddyfile` değiştiyse `restart caddy` (dosya tek başına bağlı olduğu için konteyner yeni hâlini kendiliğinden görmez), `/health` denetimi. Davranışı `scripts/canli-guncelle-test.sh` sınar ve CI'ın `kontrol` işinde koşar.

## Sonuçlar

### Avantajlar

- Birleşen her sürüm birkaç dakika içinde canlıda; demo her zaman `main`'i gösterir.
- Dağıtımın sonucu GitHub Actions'ta görünür; sağlık denetimi geçmezse iş kırmızıdır.

### Değiş tokuşlar

- `main`'e birleşen kod sunucuda root yetkili Docker ile derlenir. Bu, birleştirme kurallarına (inceleme onayı, kod sahibi, CI) güvenmek demektir; ders ölçeğinde kabul edildi.
- Geri alma otomatik değil: sağlık geçmezse lider elle önceki commit'e döner (`git reset --hard <commit>` ve aynı compose komutu).
- `.env` ve veritabanı göçleri dağıtımın dışında kalır: yeni zorunlu ortam değişkeni getiren PR (ör. #292) birleşmeden önce değer sunucuya elle girilir; aksi hâlde compose açılmaz ve iş kırmızı biter.
- CI zorunlu kontrolleri yalnız birleştirmeyi korur; dağıtım `CI` iş akışının tamamı yeşilse çalışır.

## Açık sorular

- Teslimden sonra sunucu kapanırsa iş akışı devre dışı bırakılacak mı? Karar teslim sonrasına.

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-12 | İlk taslak (#325) |
| 2026-12-21 | Durum "Önerildi"den "Kabul edildi"ye çevrildi (lider kararı, #389) |
