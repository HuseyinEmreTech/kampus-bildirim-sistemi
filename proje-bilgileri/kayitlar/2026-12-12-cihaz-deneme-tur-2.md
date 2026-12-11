---
title: "Cihazda deneme, tur 2 (canlı sunucu)"
durum: Taslak
son-guncelleme: 2026-12-12
---

# Cihazda deneme, tur 2 (#238)

← [İndeks](../00-index.md)

> **Bu sonuçlar `main` sürümüne ait değildir.** Deneme, açık PR dallarının (#283, #313-#318) yerelde birleştirildiği bir sürümle yapıldı; o birleşik commit depoda yoktur. PR'lar birleşince `main` derlemesiyle tekrarlanacak. [Tur 1](2026-12-04-cihaz-deneme-tur-1.md) demo verisiyle yapılmıştı; bu tur canlı sunucuya bağlı.

## Ortam

| Alan | Değer |
| --- | --- |
| Cihaz modeli | Samsung Galaxy A56 (SM-A566B), Android 16 |
| Denenen sürüm | Yerel birleşik dal, `flutter build apk --release --build-number=5 --dart-define=API_URL=<canlı sunucu>` |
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
| 6 | Ekran okuyucu etiketleri (#271) | Türkçe etiketler | geçti | Erişilebilirlik ağacı okundu: "Geri", "500 karakter kaldı". TalkBack sesli dinlenmedi; "Seçilen fotoğraf" etiketi telefonda görülmedi (testte doğrulandı) |
| 7 | Galeriden PNG gönder | Sunucu kabul eder | kaldı | "Fotoğraf yalnızca JPEG veya PNG olabilir." JPEG kabul edildi; PNG iki ayrı denemede reddedildi. Neden bilinmiyor (sunucu mu, uygulama mı) |
| 8 | Görevli akışı: Üstlen, Çöz | Kart Benimkiler'e geçer, çözülünce öğrenciye bildirim | geçti | Çöz gri JPEG ile, not boş denendi; öğrenci "Bildiriminiz çözüldü." gördü, okundu işaretlendi |
| 9 | Görevli detayından Üstlen (#173, yerel dal) | Geri dönünce kart Gelen'den kalkar | geçti | İlk denemede liste yenilenmiyordu (hata); düzeltmeden sonra kart kalktı, kayıt Benimkiler'de "Üstlenildi" |
| 10 | Görevli detayından Çöz (#173, yerel dal) | Sonuç fotoğrafı detayda görünür, liste güncellenir | geçti | Gri JPEG seçimi önizlemede doğrulandı; detayda "Sonuç" bölümü ve durum geçmişi var, kart "Çözüldü" oldu |

## Bulgular

1. PNG neden reddediliyor, bilinmiyor. Hüseyin'e #313 yorumunda bildirildi.
2. Kartta tarih 11.12 görünüyor, aynı kaydın detayında 12.12 (kayıt gece 00:49'da oluştu). Neden: ortak `report_card.dart` tarihi yerel saate çevirmeden (`toLocal`) yazıyor, mobil detay ekranı çeviriyor; sunucu UTC gönderdiği için gece kayıtları kartta bir gün geride kalıyor. Henüz düzeltilmedi (ortak dosya, Müberra/Fatma'ya haber verilecek).
3. Görevli detayında Üstlen/Çöz sonrası liste yenilenmiyordu; `feature/173-gorevli-detay-v5` dalında test-önce düzeltildi (#314 birleşince PR olacak).

Not: Denemede kişisel galeri fotoğrafları seçilmedi; yalnızca sahte gri test görseli kullanıldı ve telefondan silindi.
