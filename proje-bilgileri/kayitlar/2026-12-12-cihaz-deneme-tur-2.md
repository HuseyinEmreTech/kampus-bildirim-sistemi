---
title: "Cihazda deneme, tur 2 (canlı sunucu)"
durum: Taslak
son-guncelleme: 2026-12-12
---

# Cihazda deneme, tur 2 (#238)

← [İndeks](../00-index.md)

> **Bu sonuçlar `main` sürümüne ait değildir.** Deneme, açık PR dallarının (#283, #313-#318) yerelde birleştirildiği bir sürümle yapıldı; o birleşik commit depoda yoktur. 9. ve 10. satırlarda buna henüz PR'ı açılmamış yerel `feature/173-gorevli-detay-v5` dalı da eklendi. PR'lar birleşince `main` derlemesiyle tekrarlanacak. [Tur 1](2026-12-04-cihaz-deneme-tur-1.md) demo verisiyle yapılmıştı; bu tur canlı sunucuya bağlı.

## Ortam

| Alan | Değer |
| --- | --- |
| Cihaz modeli | Samsung Galaxy A56 (SM-A566B), Android 16 |
| Denenen sürüm (1-8) | Yerel birleşik dal, `flutter build apk --release --build-number=5 --dart-define=API_URL=<canlı sunucu>` |
| Denenen sürüm (9-10) | Aynı birleşik dal + `feature/173-gorevli-detay-v5`, derleme 6 ve 7 |
| Sunucu | Canlı ortam (VPS, HTTPS) |
| Hesap | Öğrenci seed hesabı (parolayı Yusuf girdi) |

## Denemeler

| # | Ne denenir | Beklenen | Sonuç | Not |
| --- | --- | --- | --- | --- |
| 1 | Karta dokun (#314) | Detay açılır | geçti | Fotoğraf, durum, geçmiş görünüyor |
| 2 | Bildirime dokun (#314) | Detay açılır, sonuç görünür | geçti | Sonuç fotoğrafı ve durum geçmişi var |
| 3 | Listede küçük resim (#316) | Yetkili istekle yüklenir | geçti | Kırık simge yok |
| 4 | Hata sonrası fotoğrafı kaldır (#313) | Kırmızı hata silinir | geçti | Gönder düğmesi gezinme tuşlarının altına girmedi |
| 5 | Büyük yazı, 2.0 (#270) | Kelime bölünmez, seçici alt alta | geçti | Kartta durum etiketi altta; ayar 1.0'a döndürüldü |
| 6 | Ekran okuyucu etiketleri (#271) | Türkçe etiketler, seçilen fotoğrafın etiketi | kaldı | Erişilebilirlik ağacında "Geri" ve "500 karakter kaldı" Türkçe. "Seçilen fotoğraf" etiketi telefonda görülmedi (yalnız testte doğrulandı); TalkBack sesli dinlenmedi. İzleme: #271 (PR #318) |
| 7 | Galeriden PNG gönder | Sunucu kabul eder | kaldı | "Fotoğraf yalnızca JPEG veya PNG olabilir." JPEG kabul edildi; PNG iki ayrı denemede reddedildi. Neden bilinmiyor. İzleme: #333 |
| 8 | Görevli akışı: Üstlen, Çöz | Kart Benimkiler'e geçer, çözülünce öğrenciye bildirim | geçti | Çöz gri JPEG ile, not boş denendi; öğrenci "Bildiriminiz çözüldü." gördü, okundu işaretlendi |
| 9 | Görevli detayından Üstlen (#173, yerel dal) | Geri dönünce kart Gelen'den kalkar | geçti | İlk denemede liste yenilenmiyordu (hata); düzeltmeden sonra kart kalktı, kayıt Benimkiler'de "Üstlenildi" |
| 10 | Görevli detayından Çöz (#173, yerel dal) | Sonuç fotoğrafı detayda görünür, liste güncellenir | geçti | Gri JPEG seçimi önizlemede doğrulandı; detayda "Sonuç" bölümü ve durum geçmişi var, kart "Çözüldü" oldu |

## Bulgular

1. PNG neden reddediliyor, bilinmiyor: #333.
2. Kartta tarih 11.12 görünüyor, aynı kaydın detayında 12.12 (kayıt gece 00:49'da oluştu). Neden: sunucu UTC gönderiyor, liste ayrıştırıcısı yerel saate çevirmiyordu. İzleme: #320 (PR #321).
3. Görevli detayında Üstlen/Çöz sonrası liste yenilenmiyordu; `feature/173-gorevli-detay-v5` dalında test-önce düzeltildi (#314 birleşince PR olacak).

Not: Denemede kişisel galeri fotoğrafları seçilmedi; yalnızca sahte gri test görseli kullanıldı ve telefondan silindi.
