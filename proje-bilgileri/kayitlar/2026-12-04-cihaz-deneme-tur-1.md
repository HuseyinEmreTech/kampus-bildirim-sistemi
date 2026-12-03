---
title: "Cihazda deneme, tur 1"
durum: Taslak
son-guncelleme: 2026-12-04
---

# Cihazda deneme, tur 1 (#238)

← [İndeks](../00-index.md)

Birleşen mobil işlerin gerçek Android telefonda denenmesi. Tablo henüz doldurulmadı. Sonuç sütununa "geçti", "kaldı" ya da "denenemedi" yazılır; kalan her satır için ayrı bir `fix` issue'su açılıp bağlantısı eklenir. Ekran görüntüleri yalnızca seed verisiyle alınır.

## Ortam

| Alan | Değer |
| --- | --- |
| Cihaz modeli |  |
| Android sürümü |  |
| `flutter --version` |  |
| Denenen commit |  |
| Sunucu nerede çalışıyor (yerel ağ adresi) |  |

## Denemeler

| # | Ne denenir | Nasıl | Beklenen | Sonuç | Not |
| --- | --- | --- | --- | --- | --- |
| 1 | Kurulum | `flutter run --release` (ya da `--profile`) gerçek cihazda | Uygulama açılır; ikon ve açılış ekranı doğru |  |  |
| 2 | Giriş ve otomatik giriş | Seed hesabıyla giriş yap, uygulamayı kapat, tekrar aç | İkinci açılışta giriş ekranı gelmez (USR 07) |  |  |
| 3 | Kamera | Bildirim oluşturmada kamerayla fotoğraf çek | Önizleme görünür, 5 MB sınırı aşılmaz (1920 px, %85) |  |  |
| 4 | Galeri | Galeriden 5 MB üstü bir fotoğraf seç | Okunur bir uyarı çıkar, form korunur |  |  |
| 5 | GPS izni verildi | Konum alanında GPS'i seç | Koordinat gelir; 15 sn içinde ya da zaman aşımı mesajı |  |  |
| 6 | GPS izni reddedildi | İzni reddet | Bina listesi açılır; bina seçmeden gönderilemez (USR 01) |  |  |
| 7 | Kaybolan fotoğraf (#195) | Geliştirici seçeneklerinde "Etkinlikleri tutma" açık; kamera açıkken uygulama kapanır | Oluşturma ekranında fotoğraf geri gelir ve "önceki çekimden" mesajı görünür. Çöz ekranında gelmez |  |  |
| 8 | Yer tarifi (#198) | 101 karakter yazmayı dene | 100'de durur; boş bırakılınca da gönderilebilir |  |  |
| 9 | Form uyarıları (#200) | Boş gönder, sonra alanları düzelt | Düzeltilen alanın uyarısı hemen kalkar |  |  |
| 10 | Dar ekran | En küçük yazı boyutu ve en büyük yazı boyutu | Kategori seçimi ve kartlar taşmaz |  |  |
| 11 | TalkBack | Giriş, liste, oluşturma ekranlarını TalkBack ile gez | Her düğme ve alan okunur; süs simgesi (#214) okunmaz |  |  |
| 12 | Bağlantı yok | Uçak modunda bir istek at | Uygulama çökmez, "ulaşılamadı" mesajı (#201 `ApiUnreachable`) |  |  |
