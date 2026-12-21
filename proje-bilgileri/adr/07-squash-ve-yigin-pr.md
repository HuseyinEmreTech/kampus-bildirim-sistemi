---
title: "ADR-07: Yalnızca Squash Birleşme ve Yığın PR Akışı"
durum: Kabul edildi
son-guncelleme: 2026-12-21
---

# ADR-07: Yalnızca Squash Birleşme ve Yığın PR Akışı

← [ADR şablonu](00-adr-template.md) · [Geliştirme süreci](../08-development-process.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi (21 Aralık 2026, lider kararı, #389).** Metin yapay zekanın yazdığı taslaktı; karar uygulamada olduğu için kabul edildi. Kural `main` korumasında Ekim 2026'dan beri uygulanıyor ([kod mimarisi, K7](../11-kod-mimarisi-ve-korumalar.md)).

## Bağlam

- Ekipteki herkes aynı `main`'e yazıyor; geçmişin okunur kalması ve her birleşmenin tek bir PR'a bağlanması isteniyor.
- Squash'ta PR başlığı `main`'deki commit mesajı olur (PR şablonu bunu söyler); PR içindeki test-önce ve kırmızı/yeşil commit'leri PR'da görünür, `main`'de tek commit olur.
- Büyük işler küçük PR'lara bölünüp üst üste (yığın) açılıyor. Squash yalnızca tek tip birleşmeye izin verdiği için yığınlarda sorun çıktı: 17 Ekim'de #60 ve 1 Kasım'da #112, #114 alt PR'ın dalı silinince otomatik kapandı ve yeniden açılamadı ([hata kayıtları](../kayitlar/hata-kayitlari.md)).

## Seçenekler

| Seçenek | Artı | Eksi |
| --- | --- | --- |
| Merge commit | Tüm commit'ler `main`'de | Geçmiş karışık; merge commit'leri çoğalır |
| Rebase ve birleştir | Doğrusal geçmiş | Commit'ler yeniden yazılır; PR ile commit eşleşmesi kaybolur |
| **Squash** | Bir PR bir commit; başlık commit mesajı olur | Yığın PR'larda ek kural gerekir; PR içi commit'ler `main`'de görünmez |

## Karar

**Yalnızca squash.** Depo ayarında yalnızca squash açıktır (merge commit ve rebase kapalı); `main` koruması doğrusal geçmiş ister, force-push ve dal silmeyi kapatır.

Yığın PR'lar için iki kural ([ayrıntı](../kayitlar/2026-10-17-yigin-pr-birlesme-sureci.md)):

1. **Çocuk PR'ı önce `main`'e retarget et, sonra alt PR'ı birleştir.** `scripts/pr-birlesme-kontrolu.sh <PR>` çalıştırılır; dalı base alan açık PR varsa `--delete-branch` kullanılmaz.
2. **Alt PR squash'landıktan sonra üst dalı `main`'in üstüne getir** (`git rebase --onto origin/main <eski-base-tip>` ya da `merge --squash`). Aksi hâlde PR diff'i alt PR'ı yeniden gösterir.

CI'daki **Dal geçmişi (orphan kontrolü)** adımı `main` ile ortak geçmişi olmayan dalı yakalar. Force-push onayı düşürür; sonrasında yeniden onay gerekir.

## Sonuçlar

### Avantajlar

- `main`'de doğrusal, bir PR bir commit geçmiş; geri almak kolay.
- PR başlığı ve numarası commit mesajında kalır.

### Değiş tokuşlar

- Yığın PR'larda elle bir rebase adımı gerekir; unutulursa PR diff'i yanıltıcı olur.
- PR içindeki ara commit'ler (kırmızı test, yeşil kod) `main`'de tek commit'te erir; test-önce kanıtı PR açıklamasında ve `scripts/gorev-kontrol.sh` çıktısında tutulur.
- Squash birleşmesi sonrası PR dalı artık `main`'in atası olmaz; dalı yeniden kullanmak çakışma doğurur.

## Açık sorular

- Yığın PR'ları sık kullanmaya devam etmek yerine tek PR'ı küçük tutmak daha basit olur mu? Kayıtlarda değerlendirilmedi.

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-12 | İlk taslak; Ekim 2026'dan beri uygulanan kuralın kaydı (#229, #300) |
| 2026-12-21 | Durum "Önerildi"den "Kabul edildi"ye çevrildi (lider kararı, #389) |
