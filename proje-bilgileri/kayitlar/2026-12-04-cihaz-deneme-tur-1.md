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
| Cihaz modeli | Samsung Galaxy A56 (SM-A566B) |
| Android sürümü | 16 (API 36) |
| `flutter --version` | Flutter 3.47.7, stable |
| Denenen commit | `c23ba74` (yerel birleşik dal; henüz `main`'de değil), `flutter build apk --release --build-number=3` |
| Sunucu nerede çalışıyor (yerel ağ adresi) | Sunucu yok: uygulama içi sahte veriyle denendi (bilgisayarda Docker ve PostgreSQL kurulu değil) |

## Denemeler

Aşağıdaki sonuçlar görevdeki sürümle (`c23ba74`) alındı. Daha önce kişisel yerel sürümle yapılan ilk tur (`996704b`) sayılmadı. 7. satır `adb` ile, "Etkinlikleri tutma" açıkken denendi.

| # | Ne denenir | Nasıl | Beklenen | Sonuç | Not |
| --- | --- | --- | --- | --- | --- |
| 1 | Kurulum | `flutter run --release` (ya da `--profile`) gerçek cihazda | Uygulama açılır; ikon ve açılış ekranı doğru | geçti |  |
| 2 | Giriş ve otomatik giriş | Seed hesabıyla giriş yap, uygulamayı kapat, tekrar aç | İkinci açılışta giriş ekranı gelmez (USR 07) | geçti | Sahte giriş şifreyi doğrulamıyor (en az 6 karakter yeter); gerçek sunucuyla yanlış şifre ayrıca denenmeli |
| 3 | Kamera | Bildirim oluşturmada kamerayla fotoğraf çek | Önizleme görünür, 5 MB sınırı aşılmaz (1920 px, %85) | geçti | Kamera izni sorulmadı (telefonun kamera uygulaması kullanılıyor) |
| 4 | Galeri | Galeriden 5 MB üstü bir fotoğraf seç | Okunur bir uyarı çıkar, form korunur | geçti |  |
| 5 | GPS izni verildi | Konum alanında GPS'i seç | Koordinat gelir; 15 sn içinde ya da zaman aşımı mesajı | geçti | İzin önceki kurulumdan verilmişti |
| 6 | GPS izni reddedildi | İzni reddet | Bina listesi açılır; bina seçmeden gönderilemez (USR 01) | geçti | Kusur: "Gönder" düğmesi en altta gezinme tuşlarının arkasında kalıyor (bulgu 1) |
| 7 | Kaybolan fotoğraf (#195) | Geliştirici seçeneklerinde "Etkinlikleri tutma" açık; kamera açıkken uygulama kapanır | Oluşturma ekranında fotoğraf geri gelir ve "önceki çekimden" mesajı görünür. Çöz ekranında gelmez | geçti | Oluşturmada geri geldi, Çöz ekranında gelmedi. Kusur: bulgu 2 |
| 8 | Yer tarifi (#198) | 101 karakter yazmayı dene | 100'de durur; boş bırakılınca da gönderilebilir | geçti |  |
| 9 | Form uyarıları (#200) | Boş gönder, sonra alanları düzelt | Düzeltilen alanın uyarısı hemen kalkar | geçti |  |
| 10 | Dar ekran | En küçük yazı boyutu ve en büyük yazı boyutu | Kategori seçimi ve kartlar taşmaz |  |  |
| 11 | TalkBack | Giriş, liste, oluşturma ekranlarını TalkBack ile gez | Her düğme ve alan okunur; süs simgesi (#214) okunmaz |  |  |
| 12 | Bağlantı yok | Uçak modunda bir istek at | Uygulama çökmez, "ulaşılamadı" mesajı (#201 `ApiUnreachable`) |  |  |

## Bulgular

1. Yeni bildirim formunda "Gönder" düğmesi, en alta kaydırılınca da alttaki sistem gezinme tuşlarının arkasında kalıyor (Android 16, kenardan kenara ekran). Basılabiliyor. `fix` issue'su henüz açılmadı.
2. Görevli Çöz ekranında çekilip uygulama kapandığı için kaybolan fotoğraf, çıkış yapılıp öğrenci hesabıyla girildikten sonra yeni bildirim formunda "Önceki çekimden kalan fotoğraf eklendi" diye geliyor. Çöz ekranı fotoğrafı geri koymuyor ama bekleyen kaydı da silmiyor. `fix` issue'su henüz açılmadı.
