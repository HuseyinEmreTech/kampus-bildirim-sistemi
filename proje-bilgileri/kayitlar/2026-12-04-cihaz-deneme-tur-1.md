---
title: "Cihazda deneme, tur 1"
durum: Taslak
son-guncelleme: 2026-12-04
---

# Cihazda deneme, tur 1 (#238)

← [İndeks](../00-index.md)

Birleşen mobil işlerin gerçek Android telefonda denenmesi. Sonuç sütununa "geçti", "kaldı" ya da "denenemedi" yazılır; kalan her satır için ayrı bir `fix` issue'su açılıp bağlantısı eklenir. Ekran görüntüleri yalnızca seed verisiyle alınır.

## Ortam

| Alan | Değer |
| --- | --- |
| Cihaz modeli | Samsung Galaxy A56 (SM-A566B) |
| Android sürümü | 16 (API 36) |
| `flutter --version` | Flutter 3.47.7, stable |
| Denenen commit | `c23ba74` (yerel birleşik dal; henüz `main`'de değil), `flutter build apk --release --build-number=3` |
| Sunucu nerede çalışıyor (yerel ağ adresi) | Sunucu yok: uygulama içi sahte veriyle denendi (bilgisayarda Docker ve PostgreSQL kurulu değil) |

## Denemeler

Aşağıdaki sonuçlar görevdeki sürümle (`c23ba74`) alındı. Daha önce kişisel yerel sürümle yapılan ilk tur (`996704b`) sayılmadı. 7. satır `adb` ile, "Etkinlikleri tutma" açıkken denendi. 12. satır için aynı commit sunucu adresiyle ayrıca derlendi.

| # | Ne denenir | Nasıl | Beklenen | Sonuç | Not |
| --- | --- | --- | --- | --- | --- |
| 1 | Kurulum | `flutter run --release` (ya da `--profile`) gerçek cihazda | Uygulama açılır; ikon ve açılış ekranı doğru | geçti |  |
| 2 | Giriş ve otomatik giriş | Seed hesabıyla giriş yap, uygulamayı kapat, tekrar aç | İkinci açılışta giriş ekranı gelmez (USR 07) | geçti | Sahte giriş şifreyi doğrulamıyor (en az 6 karakter yeter); gerçek sunucuyla yanlış şifre ayrıca denenmeli |
| 3 | Kamera | Bildirim oluşturmada kamerayla fotoğraf çek | Önizleme görünür, 5 MB sınırı aşılmaz (1920 px, %85) | geçti | Kamera izni sorulmadı (telefonun kamera uygulaması kullanılıyor) |
| 4 | Galeri | Galeriden 5 MB üstü bir fotoğraf seç | Okunur bir uyarı çıkar, form korunur | geçti |  |
| 5 | GPS izni verildi | Konum alanında GPS'i seç | Koordinat gelir; 15 sn içinde ya da zaman aşımı mesajı | geçti | İzin önceki kurulumdan verilmişti |
| 6 | GPS izni reddedildi | İzni reddet | Bina listesi açılır; bina seçmeden gönderilemez (USR 01) | geçti | Kusur: "Gönder" düğmesi en altta gezinme tuşlarının arkasında kalıyor (bulgu 1) [#268](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/268) |
| 7 | Kaybolan fotoğraf (#195) | Geliştirici seçeneklerinde "Etkinlikleri tutma" açık; kamera açıkken uygulama kapanır | Oluşturma ekranında fotoğraf geri gelir ve "önceki çekimden" mesajı görünür. Çöz ekranında gelmez | geçti | Oluşturmada geri geldi, Çöz ekranında gelmedi. Kusur: bulgu 2 [#269](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/269) |
| 8 | Yer tarifi (#198) | 101 karakter yazmayı dene | 100'de durur; boş bırakılınca da gönderilebilir | geçti |  |
| 9 | Form uyarıları (#200) | Boş gönder, sonra alanları düzelt | Düzeltilen alanın uyarısı hemen kalkar | geçti |  |
| 10 | Dar ekran | En küçük yazı boyutu ve en büyük yazı boyutu | Kategori seçimi ve kartlar taşmaz | kaldı | En küçük boyutta sorun yok. En büyük boyutta (2.0) kategori düğmelerinde ve liste kartında kelimeler ortadan bölünüyor (bulgu 3) [#270](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/270). `adb` ile ayarlandı, sonra 1.0'a döndürüldü |
| 11 | TalkBack | Giriş, liste, oluşturma ekranlarını TalkBack ile gez | Her düğme ve alan okunur; süs simgesi (#214) okunmaz | kaldı | TalkBack açılıp sesli dinlenmedi; yalnızca erişilebilirlik ağacı okundu. Düğme ve alanların adı var; bulgu 4 [#271](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/271) |
| 12 | Bağlantı yok | Uçak modunda bir istek at | Uygulama çökmez, "ulaşılamadı" mesajı (#201 `ApiUnreachable`) | geçti | `API_URL=https://192.0.2.1` derlemesi, uçak modu: çökme yok; listede "Bildirimler yüklenemedi", girişte "Sunucu hatası, tekrar deneyin" (mesaj bağlantıdan söz etmiyor) |

## Bulgular

1. Yeni bildirim formunda "Gönder" düğmesi, en alta kaydırılınca da alttaki sistem gezinme tuşlarının arkasında kalıyor (Android 16, kenardan kenara ekran). Basılabiliyor. `fix` issue'su: [#268](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/268).
2. Görevli Çöz ekranında çekilip uygulama kapandığı için kaybolan fotoğraf, çıkış yapılıp öğrenci hesabıyla girildikten sonra yeni bildirim formunda "Önceki çekimden kalan fotoğraf eklendi" diye geliyor. Çöz ekranı fotoğrafı geri koymuyor ama bekleyen kaydı da silmiyor. `fix` issue'su: [#269](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/269).
3. En büyük yazı boyutunda "Temizlik" ve "Güvenlik" düğmeleri, listedeki yer adı ve tarih ortadan bölünüyor ("Temi/zlik", "12.10.202/6"). Kart ortak dosyada (`lib/ortak/`). `fix` issue'su: [#270](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/270).
4. Ekran okuyucu etiketlerinde "Back", "Tab 1 of 3", "500 characters remaining" İngilizce; oluşturma formundaki seçilen fotoğrafın etiketi yok. `fix` issue'su: [#271](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/271).

Not: 10-12. satırlar ve 7. satır `adb` ile denendi. Denemeler sırasında Samsung Otomatik Engelleyici süresiz kapatıldı; telefonun sahibi geri açacak.


## Düzeltmelerin yerel doğrulaması (tur sonrası)

Düzeltmeler yalnızca yerel `fix/238-cihaz-bulgulari` dalındadır (`c5013d6`); `main`'de değildir ve yukarıdaki tablo sonuçlarını değiştirmez. Aynı telefonda, demo derlemesiyle `adb` üzerinden denendi.

| Bulgu | Durum | Telefonda denenen |
| --- | --- | --- |
| 1 Gezinme tuşları | Düzeltildi | En büyük yazıda yeni bildirim formunda "Gönder" tuşların üstünde. Çöz ve görevli detay ekranları da denendi: ekran yoğunluğu geçici olarak 600 yapılıp (sonra sıfırlandı) en alta kaydırıldığında son öğe tuşların üstünde. Yalnızca bu uç ayarda Çöz başlığı "Çözüldü işare…" diye kısalıyor ve düğme yazısı iki satıra inip kenara yaklaşıyor; normal yoğunlukta en büyük yazıda sorun yok |
| 2 Kaybolan fotoğraf | Düzeltildi | Görevli Çöz ekranında "Etkinlikleri saklama" açıkken çekildi; çıkış ve öğrenci girişinden sonra yeni formda fotoğraf çıkmadı. Ayar sonra kapatıldı |
| 3 Büyük yazı | Düzeltildi | Kategori adları dikey dizilişte bütün; liste kartında yer adı ve tarih bütün. Kart ortak dosyada |
| 4 Ekran okuyucu | Düzeltildi | Seçilen fotoğraf "Seçilen fotoğraf" etiketiyle görünüyor; `flutter_localizations` ile (ayrı yerel dal `fix/238-turkce-etiketler`, `b5ad09d`, Hüseyin onayı bekliyor) "Geri", "Sekme 1 / 3", "500 karakter kaldı" okunuyor. Erişilebilirlik ağacından bakıldı, TalkBack sesli dinlenmedi |

Otomatik testler: 216 test (Türkçe dil dalında 217) ve 13 mimari testi geçti, `flutter analyze --fatal-infos` temiz.
