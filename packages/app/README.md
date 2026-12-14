# campus_app

Campus Report'un Flutter (Android) mobil istemcisi. Dart çekirdeğinin REST API'sini kullanır; bağımlılıkları `campus_contracts` ve `pubspec.yaml`'daki onaylı paketlerdir (`http`, `flutter_secure_storage`, `image_picker`, `geolocator`).

## Klasörler

| Yol | Ne |
| --- | --- |
| `lib/main.dart` | Kök giriş noktası; `lib/mobil/main.dart`'ı açar |
| `lib/mobil/` | Yalnız mobil: giriş, öğrenci bildirimleri (oluşturma, liste, detay), görevli listesi (üstlenme, çözme), bildirimler, demo verisi (`demo/`) |
| `lib/ortak/` | Mobil ve web'in paylaştığı kod: bildirim kartı, durum rozeti, ekran genişliği kırılımları |
| `lib/web/` | Flutter Web, **donduruldu** ([ADR-05](../../proje-bilgileri/adr/05-web-yuzeyi-html-js.md)): yeni iş açılmaz, uygulama bu kodu açmaz, yalnızca `test/widget/` testleri kullanır. Web yüzeyi kökteki [`web/`](../../web/README.md) istemcisidir; silinmesi teslim sonrasına bırakıldı (#222) |

## Çalıştırma

```bash
cd packages/app
flutter run --dart-define=API_URL=https://194-62-52-90.sslip.io   # canlı sunucu
flutter run                                                     # demo verisi, sunucusuz
```

- `API_URL` verilince giriş, bildirimler, fotoğraflar ve bina listesi o sunucudan gelir; hesaplar sunucuda açılmış olmalıdır.
- `API_URL` verilmezse uygulama demo verisiyle çalışır: e-posta "gorevli" ile başlıyorsa görevli, değilse öğrenci olarak girilir (şifre en az 6 karakter).
- İki modda da fotoğraf telefonun kamerasından ya da galerisinden, konum GPS'ten alınır. Oturum telefonda şifreli saklanır (`flutter_secure_storage`); uygulama yeniden açılınca kayıtlı oturumla devam eder.

## Testler

```bash
cd packages/app
flutter test
```

CI aynı komutu Flutter 3.47.0 ile çalıştırır (`.github/workflows/ci.yml`).
