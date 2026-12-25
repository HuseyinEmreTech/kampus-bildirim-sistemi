---
title: Teknoloji Değişiklikleri
durum: Güncel
son-guncelleme: 2026-12-25
---

# Teknoloji Değişiklikleri

← [İndeks](../00-index.md)

Projede teknoloji yığınına eklenen, değiştirilen veya elenen her şey burada tarihiyle tutulur. Geri dönülmesi zor olanlar ayrıca [ADR](../adr/00-adr-template.md) olur.

## Güncel yığın

| Konu | Seçim | Durum |
| --- | --- | --- |
| İstemci | Flutter (Dart 3.13.0, Flutter 3.47.0) | Kabul |
| Sunucu | Dart (Shelf) | Kabul ([ADR-01](../adr/01-dart-backend-postgresql.md)) |
| Veritabanı | PostgreSQL 16 | Kabul |
| Repo düzeni | Dart pub workspace, 6 paket, mimari test | Kabul ([korumalar](../11-kod-mimarisi-ve-korumalar.md)) |
| CI | GitHub Actions | Kabul, kullanımda ([plan](../planlar/2026-10-02-repo-iskeleti.md)) |
| Konum | GPS (`geolocator`); izin yoksa bina listesi | Kabul |
| Konteyner | Podman, podman-compose | Kabul |
| Kod kalitesi | Yerelde `dart analyze`, `flutter analyze`, `dart test --coverage`; PR'da SonarQube Cloud Free | Kabul, uygulanıyor ([ADR-02](../adr/02-kalite-araci-sonarqube-cloud.md)) |
| Dokümantasyon | Markdown, Obsidian vault (`proje-bilgileri`) | Kabul |
| Bilgi grafiği | Graphify | Değerlendiriliyor, kurulmadı |

## Değişiklik günlüğü

| Tarih | Konu | Önce | Sonra | Neden |
| --- | --- | --- | --- | --- |
| 2026-09-25 | Proje türü | Aday havuzu (ders README'sindeki klon proje önerileri, RAG tabanlı bilgi tabanı) | Kampüs sorun bildirim sistemi | Küçük kapsam, çok backend malzemesi (rol yetkisi, durum akışı, dosya yükleme, sayfalama, test) |
| 2026-09-25 | İstemci | Belirsiz | Flutter (Dart) | Hâkim olunan dil ve framework |
| 2026-09-25 | Konteyner | Docker | Podman | Docker kurulu değil; Podman komutları büyük ölçüde aynı, derste izin verildi |
| 2026-09-25 | Veritabanı | Belirsiz | PostgreSQL 16 (öneri) | İlişkisel model ve işlem (transaction) desteği |
| 2026-09-30 | Sunucu | Belirsiz | Dart (Shelf) önerisi | Tek dil; [ADR-01](../adr/01-dart-backend-postgresql.md) |
| 2026-09-30 | Alternatif | - | Firebase değerlendirildi, önerilmedi | Backend mimarisini gizler; Rule 02 ve Rule 04 için güvenlik kuralları ve işlemler gerekir |
| 2026-09-30 | Alternatif | - | Serverpod değerlendirildi, önerilmedi | Çok şeyi gizler; akışı anlamak önceliğimiz |
| 2026-09-30 | Dokümantasyon | Tek tek notlar | Haftalık, commit, hata, SonarQube ve araç kayıtları | Süreci ve kararları izlenebilir tutmak |
| 2026-09-30 | Kod kalitesi aracı | SonarQube (Dart taraması varsayımı) | Dart için `dart analyze`, `flutter analyze` ve kapsam; SonarQube repo düzeyinde | SonarQube Community 26.9.0.129388'de Dart dili yok (0 kural), API ile doğrulandı |
| 2026-09-30 | Kod kalitesi aracı | Yerel SonarQube Community (Dart taraması varsayımı) | Dart taraması için SonarQube Cloud Free önerisi | Araştırma: Dart yalnızca Developer Edition ve Cloud'da; ücretsiz Cloud planı herkese açık projeler için sınırsız ([araştırma](sonarqube-puanlari.md#dart-desteği-araştırması-2026-09-30)) |
| 2026-09-30 | Alternatif kalite araçları | - | Codacy, DeepSource, Codecov, CodeScene, DCM değerlendirildi | Öğrenci e-postası ve SonarQube benzeri araç sorusu; ayrıntı: [araştırma](sonarqube-puanlari.md#öğrenci-hesabı-ve-sonarqube-benzeri-araçlar) |
| 2026-09-30 | Kod kalitesi aracı | Alternatifler ayrı ayrı | Karşılaştırma matrisiyle karar önerisi: SonarQube Cloud Free ve yerel analiz; yerel SonarQube sunucusu kurulmayacak | [ADR-02](../adr/02-kalite-araci-sonarqube-cloud.md) |
| 2026-09-30 | Bilgi grafiği | Yok | Graphify değerlendirmeye alındı | LLM'lerin projeyi daha iyi anlaması; kod oluşunca denenecek |
| 2026-10-02 | Repo düzeni | Tek klasör varsayımı | Dart pub workspace, katman başına paket; Flutter 3.47.0 ile yerelde denendi | Katman ihlalini derleme ve mimari testle engellemek ([korumalar](../11-kod-mimarisi-ve-korumalar.md)) |
| 2026-10-02 | Konum | Yalnızca GPS | GPS; izin yoksa bina listesi | Kullanıcı izin vermezse de bildirim açılabilsin |
| 2026-10-02 | Kayıt sistemi | Commit başına kayıt dosyası ve betik | PR açıklaması kayıt; kişi başına günlük rapor (`ekip/raporlar/`) | 4 kişide ortak indeks dosyası merge çakışması üretir |
| 2026-10-15 | EXIF temizleme (Rule 07) | Seçilmedi | `image` 4.12.0 ile yeniden kodlama (yalnızca pikseller kalır); 25 megapiksel üstü açılmaz | Elle EXIF bölümü kırpmaya göre gizlenmiş içeriği de temizler. Yerel denemede 12 MP, 5,5 MB JPEG yaklaşık 1,7 sn ve 120 MB bellek; sunucuda ölçülmedi |
| 2026-11-01 | E2E test altyapısı | Yok | Python + pytest + requests (`test/e2e/`); sunucu kapalıyken testler atlanır, seed betiği ve rehber eklendi | QA/E2E ayağı ADR-04 kapsamında; ürün bağımlılığı değil, test aracı. Hüseyin onayı: #132 (2026-11-01) |
| 2026-10-31 | Sonar kapsam ölçütü | `bin/server.dart` kapsam içi (kapıyı %77,8'e düşürüyordu) | `sonar.coverage.exclusions` ile `bin/*.dart` kapsam dışı | `bin/server.dart` bağlama satırları; birleştirme testi yok. Kabul ölçütü değişti: uç/iş katmanı %80'de kalır, bağlama dosyası hariç |
| 2026-11-24 | Sonar kapsam ölçütü (web) | `web/js` kapsam içi; tarayıcı testleri LCOV üretmediği için yeni kod kapsamı hep %0 görünüyordu | `sonar.coverage.exclusions`'a `web/js/**` eklendi; kod kokusu, hata ve güvenlik taraması sürüyor, yalnızca kapsam ölçümü dışarıda | Web testleri (`web/tests/index.html`) tarayıcıda koşuyor ve Sonar'a rapor veremiyor. 20 satırı aşan ilk web PR'ı (#194) zorunlu kontrolü bu yüzden kırdı; önceki web PR'ları 20 satır altında kaldığı için kapsam koşulu uygulanmamıştı. Alternatif jsdom + c8 ile Node'da ölçmekti; yeni paket gerektirdiği ve kazancı düşük olduğu için seçilmedi. Web testleri elle ve PR'da tarayıcıda koşulmaya devam eder |
| 2026-10-31 | C# istatistik servisi | Yok (tek dil: Dart) | `services/rapor-istatistik/`: .NET 10 minimal API, salt okunur PostgreSQL bağlantısı, çekirdeğin JWT'siyle doğrulama; `GET /health`, `GET /api/stats/summary`, CSV dışa aktarma | ADR-04'ün C# ayağı; okuma ağırlıklı işler çekirdekten ayrıldı. Çekirdek veritabanına yazma yok (`default_transaction_read_only=on`). ADR-04 hâlâ "Önerildi"; CI'da `dotnet test` işi henüz yok |
| 2026-10-31 | Yan servis yerleşimi | Belirsiz | `services/<ad>/` üst düzey klasör; çekirdeğe yalnızca HTTP ile bağlanır, `packages/` altına girmez | Python (`python-report-service`) ve C# servisi aynı düzeni paylaşsın; [kod mimarisi](../11-kod-mimarisi-ve-korumalar.md) bölüm 1-2 güncellendi |
| 2026-11-01 | Python rapor servisi | Yok | `services/python-report-service/` (FastAPI): çekirdekten `GET /api/reports` sayfalarını okuyup CSV döndürür; çekirdeğe yazma yok, giriş görevli belirteci ile | ADR-04'ün Python ayağı; tek yönlü okuyucu servis. Docker health check, 23+ test, Sonar kapsamı %90. Hüseyin onayı: #129 (2026-11-01) |
| 2026-10-27 | Mobil konum (GPS) | Flutter paketi seçilmedi; ekranlar `LocationProvider` arayüzüyle sahte konumla çalışıyordu | `geolocator` 14.1.2 (`flutter pub add` ile); 15 sn zaman aşımı, yüksek doğruluk; Android manifest'e `ACCESS_COARSE_LOCATION` ve `ACCESS_FINE_LOCATION` | USR 01 konum; izin yoksa ya da alınamazsa bina listesi. Hüseyin onayı: #21 yorumu (2026-10-18). Cihazda denenmedi |
| 2026-10-27 | Mobil oturum saklama | Oturum yalnızca bellekte; uygulama kapanınca düşüyordu | `flutter_secure_storage` 11.2.0, varsayılan Android şifrelemesi (README: RSA OAEP + AES-GCM); oturum tek anahtarda JSON. Manifest'te `android:allowBackup="false"` | USR 07 otomatik giriş; belirteçler düz metin saklanmasın. Yedekleme kapalı: paket README'sine göre yedekten dönen kayıt "Failed to unwrap key" hatası verebilir. En düşük Android SDK 23 gerekir, uygulama `flutter.minSdkVersion` kullanıyor. Hüseyin onayı: #21 yorumu (2026-10-18). Cihazda denenmedi |
| 2026-10-27 | Mobil fotoğraf (kamera/galeri) | Seçilmedi; ekranlar `PhotoPicker` arayüzüyle sahte seçiciyle çalışıyordu | `image_picker` 1.2.4 (`flutter pub add` ile); fotoğraf en fazla 1920 px genişlik ve %85 JPEG kalitesiyle istenir | USR 01 ve USR 06 fotoğraf zorunlu; 5 MB sınırı (Rule 07) aşılmasın. Hüseyin onayı: #21 yorumu (2026-10-18). Android'de ek ayar gerekmediği varsayıldı; bellek azken Android uygulamayı kapatırsa fotoğraf `retrieveLostData` ile, fotoğraf alanı yeniden açılınca geri alınır. Cihazda doğrulanmadı |
| 2026-10-31 | Mobil HTTP istemcisi | Yok; ekranlar arayüzlerle sahte/demo kaynakla çalışıyordu | `http` 1.6.0 (`flutter pub add` ile; daha önce dolaylı bağımlılıktı); ortak `ApiClient`: `Authorization: Bearer`, JSON, 20 sn zaman aşımı (fotoğraf yükleyen istekte 45 sn, sunucunun 30 sn gövde süresinden uzun), hata gövdesi `{error:{code,message}}` sonuç tipine, 401'de (giriş/yenileme uçları ve yanlış şifre hariç) oturum kapatma çağrısı; TLS ve soket hataları da "ulaşılamadı" | Kaynaklar sunucuya geçerken her biri aynı kuralı tekrar yazmasın. `dio` yerine `http`: daha küçük, ihtiyaç yalnızca bu. Hüseyin onayı: #21 yorumu (2026-10-18). Sunucu uçları `main`'de (#116-#123, #190); istemci henüz ekranlara bağlı değil, gerçek sunucuyla denenmedi |
| 2026-11-09 | Canlı ortamda HTTPS | Yok (sunucu yalnızca HTTP, 8080) | Caddy 2 (`caddy:2-alpine`), `compose.prod.yaml`'da isteğe bağlı `https` profili; ayarlar `Caddyfile` (6 MB istek sınırı, HSTS, `nosniff`, sunucu başlıkları gizli). Caddy ağda sabit IP alır, sunucu `TRUSTED_PROXIES` ile yalnızca ona güvenir; `8080` varsayılan olarak yalnızca `127.0.0.1`'e açık | Sertifikayı kendisi alıp yeniler, yapılandırması birkaç satır (Nginx + certbot'a göre sade). Ürün koduna bağımlılık eklemez, yalnızca imaj. Gerçek alan adıyla sertifika alma doğrulanmadı. İnceleme düzeltmeleri: PR #203 (26 Kasım denetimi, #249) |
| 2026-12-12 | Mobil Türkçe dil ayarı | Yok: Flutter'ın kendi metinleri İngilizce (geri düğmesi "Back", sayaç "characters remaining") | `flutter_localizations` (Flutter SDK'nın parçası; yanında dolaylı olarak `intl` gelir), `locale: tr` | Cihaz denemesi tur 1 (#238) bulgusu: ekran okuyucu İngilizce metin okuyordu. Onay: Hüseyin, [#271](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/271) |
| 2026-12-14 | Sürüm yayını (Release ve Packages) | Yok; APK elle derlenip elle paylaşılıyordu, GitHub'da sürüm ve paket yoktu | `.github/workflows/yayin.yml`: GitHub'da sürüm yayınlanınca APK (Flutter 3.47.0, JDK 17, canlı adres) sürüme eklenir; Dart sunucusu, Python ve C# imajları `ghcr.io/huseyinemretech/`'e gönderilir. Eklenen tek action GitHub'ın kendi `actions/setup-java`'sı; sır yok (`GITHUB_TOKEN`) | Lider kararı (#361). APK debug anahtarıyla imzalı; kalıcı imza teslim sonrası |
| 2026-12-25 | C# servisinde `Microsoft.Bcl.Cryptography` | Dolaylı bağımlılık, 10.0.2 (`JwtBearer` üzerinden) | 10.0.16'ya doğrudan sabitlendi | CVE-2026-128145 (yüksek, hizmet engelleme). `JwtBearer` 10.0.16 da 10.0.2'yi getirdiği için yalnızca onu yükseltmek yetmiyor (#389) |

## Elenenler

| Seçenek | Neden elendi |
| --- | --- |
| .NET / C# | Kurulu değil; hâkim olunan dil değil |
| Mikroservis, mesaj kuyruğu, önbellek | Ölçek küçük; gereksiz karmaşıklık borcu |
| Firebase, Serverpod | Yukarıda |

## 9 Aralık 2026

- [#180](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/180): CI işine PostgreSQL 16, seed ve gerçek HTTP sunucusuyla çalışan E2E eklendi. Sunucu erişilemiyorsa iş hata verir. Adımlar [E2E test rehberinde](../ekip/test-rehberi.md#6-github-actions). PR [#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204) 15 Kasım'da açıldı, 9 Aralık'ta birleşti ve #180'i kapattı.
