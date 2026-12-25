---
title: SonarQube Puanları ve Bulgu Çözüm Günlüğü
durum: Güncel
son-guncelleme: 2026-12-25
---

# SonarQube Puanları ve Bulgu Çözüm Günlüğü

← [İndeks](../00-index.md)

Her kod commit'inden sonra tarama yapılır; sonuçlar ve çözülen bulgular burada tutulur. Değerler SonarCloud API'sinden alınır, uydurulmaz.

## Araç durumu

| Araç | Durum |
| --- | --- |
| SonarQube Cloud (`https://sonarcloud.io`) | **Doğrulandı (2026-10-24):** GitHub Actions `sonar.yml` ile her PR ve `main` push'ta tarama; 96 dosya dizinli, kalite kapısı yeşil |
| SonarQube (`http://localhost:9005`) | **Doğrulandı (2026-09-30):** `sonarqube:community` 26.9.0.129388 konteyneri yaklaşık 30 saniyede `UP` oldu, arayüz `200` döndü; deneme sonrası konteyner silindi |
| SonarQube'un Dart desteği | **Community'de yok** (yerelde doğrulandı). **Developer Edition ve SonarQube Cloud'da var**; ücretsiz Cloud planı önerildi (aşağıdaki araştırma) |
| `dart analyze`, `flutter analyze` | Yedek: kod oluşunca her commit'te çalıştırılır |
| Test kapsamı (coverage) | **Ölçülüyor (2026-10-24):** LCOV (`coverage/lcov.info`); Dart kapsamı %80,1 (24 Ekim), proje kapsamı %94,3 (6 Aralık). Web JS kapsamı `node web/tests/coverage.mjs` ile ölçülüyor (#299, 15 Aralık: %98,0, 529/540 satır; SonarCloud PR taramasında toplam kapsam %95,5). **20 Aralık, `main` (#380 birleştikten sonra):** proje %95,6; `web` %98,0, `packages/server` %97,5, `packages/domain` %96,7, `packages/app` %94,6, `services/python-report-service` %92,0 (SonarCloud API, klasör bazında `coverage`). Python kapsam XML'i Sonar'a gönderilecek şekilde yapılandırıldı; Cloud sonucu ilk CI çalışmasında doğrulanacak |
| C# servisi (`services/rapor-istatistik`) | **Sonar dışında (2026-11-26, #250).** Testleri CI'daki `C# rapor-istatistik` işinde her PR'da çalışıyor (`dotnet test`); Sonar analizi yok, gerekçesi aşağıda |

## Python servis analizi (2026-10-25)

`services/python-report-service/app` Sonar kaynaklarına, `tests` Sonar testlerine
eklendi. Sonar işinde Python 3.12 ve `requirements-dev.txt` kurulup pytest-cov
ile `coverage.xml` üretiliyor; `sonar.python.coverage.reportPaths` bu dosyayı
okuyor. Yerel Docker doğrulamasında 23 test geçti ve toplam kapsam %87 ölçüldü.
Bu yalnızca test/rapor üretiminin doğrulamasıdır; SonarCloud analizi ve kalite
kapısı sonucu **ilk CI taramasına kadar doğrulanmadı**.

## C# ve web testleri CI'da (2026-11-26, #250)

26 Kasım denetiminde (#249) web ve C# testlerinin hiçbir CI işinde çalışmadığı görüldü. `.github/workflows/ci.yml`'e iki iş eklendi:

| İş | Ne yapar | Kırmızı olunca |
| --- | --- | --- |
| `C# rapor-istatistik` | `services/rapor-istatistik` içinde `dotnet test RaporIstatistik.slnx` (.NET 10) | Lider birleştirmez |
| `Web testleri` | `web/` küçük bir HTTP sunucusundan verilir, `web/tests/index.html` başsız Chrome'da açılır; sonuç `data-result` alanından (`pass` / `fail`) okunur | Lider birleştirmez |

İki iş bugün zorunlu kontrol (22 Aralık `gh api .../branches/main/protection` doğrulaması): zorunlu kontroller **SonarCloud Code Analysis**, **C# rapor-istatistik** ve **Web testleri**. Zorunlu kontrollere ne zaman eklendikleri bu kayıtta doğrulanmadı.

Web test sayfasında 16 test var (#250'de 17 yazıyordu; doğru sayı 16, CI'da da 16/16). Web işi yerelde iki yönde denendi: testler geçince 16/16 ve çıkış 0, bir test bilerek bozulunca 15/16 ve çıkış 1. CI'daki ilk çalıştırmanın sonucu PR'da.

**C# Sonar dışında, çünkü** SonarQube Cloud C# kodunu yalnızca SonarScanner for .NET ile (`begin` → `dotnet build` → `end`) analiz ediyor. Bizim taramamız ise `sonarqube-scan-action` ile Dart, Python ve web kodunu tek proje anahtarında analiz ediyor. Bakılan iki yol:

- **Ayrı bir Sonar projesi:** Sonar organizasyonunda proje açmak ve yeni bir belirteç (`SONAR_TOKEN`) eklemek yönetici (lider) yetkisi ister.
- **Bütün depoyu .NET tarayıcısıyla tek analizde taramak:** Dart kapsamının ve mevcut ayarların bu yolla aynı kalıp kalmayacağı **doğrulanmadı**. Teslime dört hafta kala yeşil olan kalite kapısını riske atmak istemedik.

Şimdilik C# kalitesi CI'daki testlerle ölçülüyor. Lider ayrı proje açarsa C# taraması `sonar.yml`'e ayrı bir iş olarak eklenebilir.

## Doğrulama kaydı (2026-09-30)

Yöntem: `podman run -d -p 127.0.0.1:9005:9000 -e SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true docker.io/library/sonarqube:community`; durum `/api/system/status` ile beklendi, sonra API sorgulandı.

| Kontrol | Sonuç |
| --- | --- |
| Sürüm ve durum | 26.9.0.129388, `STARTING` sonra `UP` (yaklaşık 30 saniye) |
| Arayüz | `http://127.0.0.1:9005/` → HTTP 200 |
| Dart dili (`/api/languages/list`) | Yok |
| Dart kuralları (`/api/rules/search?languages=dart`) | 0 kural |
| Kurulu eklentiler | `cayc`, `csharp`, `flex`, `go`, `iac`, `jacoco`, `java`, `javascript`, `javasymbolicexecution`, `kotlin`, `php`, `python`, `ruby`, `rust`, `sonarscala`, `text`, `vbnet`, `web`, `xml` |
| Desteklenen diller | `cs`, `css`, `docker`, `go`, `java`, `js`, `json`, `jsp`, `kotlin`, `php`, `py`, `ruby`, `rust`, `scala`, `secrets`, `terraform`, `text`, `ts`, `vbnet`, `web`, `xml`, `yaml` ve bulut şablon dilleri |
| Not | Konteyner gömülü H2 veritabanıyla çalıştı; bu yalnızca değerlendirme içindir. Kalıcı kullanım için PostgreSQL destekli compose gerekir |

### Sonuç (yerel doğrulama)

SonarQube Community yerelde çalışıyor ama **Dart dilini taramıyor**. Yerelde yalnızca `secrets`, `docker`, `yaml`, `json` ve `text` taraması yapabilir. Dart için seçenekler aşağıdaki araştırmada.

## Yerel–bulut karşılaştırması (2026-10-24)

Aynı depo, aynı `sonar-project.properties` ile yerel SonarQube Community'de (26.9.0, `127.0.0.1:9005`) tarandı. Amaç: Cloud'un sonuçlarının doğru olup olmadığını çapraz kontrol etmek.

| Ölçüt | Yerel Community | SonarQube Cloud | Sonuç |
| --- | --- | --- | --- |
| Dizinlenen dosya | 10 (yalnız `web/`) | 98 (88 Dart + 10 web) | Bulut Dart'ı görüyor; yerel göremiyor (eklenti yok) |
| `web/` ncloc | 586 | 586 | Aynı |
| `web/` code smell | 1 (`javascript:S7721`, `web/js/api.js:24`) | 1 (aynı kural, aynı dosya) | Aynı |
| `web/` bug | 0 | 0 | Aynı (#103 düzeltmesinden sonra) |
| `web/` güvenlik açığı / hotspot | 0 / 0 | 0 / 0 | Aynı |
| `web/` coverage | %0 (JS kapsamı üretilmiyor) | %0 | Aynı |
| Proje toplam coverage | Ölçülemiyor (Dart eklentisi yok) | %80,9 | Yerel doğrulayamaz |
| Dart bulguları (3 × `dart:S107`) | Görünmüyor | 3 | Yerel doğrulayamaz |

Sonuç: Bulut, doğrulanabilen web alt kümesinde yerelle birebir aynı sonucu veriyor (10 dosya, 586 ncloc, aynı tek bulgu, 0 bug). Dosya sayısı depoyla tutarlı (98). Dart tarafı Community'de eklenti olmadığı için yerelde çapraz kontrol edilemiyor; bu bir bulut hatası değil, araç sınırı. Dart kapsamı ve bulgular Cloud'dan alınmaya devam eder.

### Yerel çalıştırma notu (2026-10-24)

Bu makinede yerel taramayı çalıştırırken çıkan üç engel ve çözümü:

- Disk %95 doluydu; Elasticsearch "high disk watermark" nedeniyle dizin yazmadı ve SonarQube kapandı. Geçici veri klasörü `/tmp`'ye bağlandı.
- Rootless podman uid eşlemesi: `--userns=keep-id:uid=1000,gid=0` (yoksa konteynerdeki `sonarqube` kullanıcısı veri klasörüne yazamıyor).
- SELinux: birim bağlama `:Z` etiketiyle yapıldı.
- Konteyner `sonarqube:community` 26.9.0.129388, `127.0.0.1:9005`; tarayıcı `sonarsource/sonar-scanner-cli:latest`; yerel geçici yönetici hesabı (parola yazılmaz). Deneme sonrası konteyner ve geçici veri silindi.
- Depo klasöründe izlenmeyen yerel bir `gizli/` klasörü var; tarayıcı içindeki `tsconfig.json`'u bağlam için gördü ama kapsam dışı olduğu için analiz etmedi.

## Dart desteği araştırması (2026-09-30)

Soru: Dart/Flutter kodunu SonarQube ile nasıl tarayabiliriz? Bilgiler resmi Sonar dokümanlarından ve Sonar topluluk forumundan alındı; erişim tarihi 30 Eylül 2026.

### Bulgular

| # | Bulgu | Kaynak |
| --- | --- | --- |
| 1 | **Dart analizi Community sürümünde yok.** Sonar çalışanı 8 Kasım 2024'te: "Şimdilik Dart analizini Community Build'e getirme planımız yok" | [Sonar Community forumu](https://community.sonarsource.com/t/dart-flutter-support-availability-in-sonarqube-community-edition/130038) |
| 2 | Dart analizi **Developer Edition** ve üzeri ile **SonarQube Cloud**'da var | Aynı forum ve [Sonar duyurusu](https://www.sonarsource.com/blog/announcing-sonar-support-for-dart-elevate-your-code-quality/) |
| 3 | Dart 3 ile 3.13 arası **tam destekli**, Dart 2 destekli. Bizim sürümümüz Dart 3.13.0 | [SonarQube Cloud Dart dokümanı](https://docs.sonarsource.com/sonarqube-cloud/analyzing-source-code/languages/dart) |
| 4 | Analizden önce `flutter pub get` / `dart pub get` ve **tam başarılı bir derleme** önerilir; yoksa sonuçlar eksik olabilir. `Generated` yorumu olan dosyalar varsayılan olarak yok sayılır | Aynı doküman |
| 5 | **Kapsam:** LCOV raporu, `sonar.dart.lcov.reportPaths=coverage/lcov.info`; Flutter için `flutter test --coverage`, saf Dart için `dart pub global run coverage:test_with_coverage` | [Dart test coverage](https://docs.sonarsource.com/sonarqube-server/analyzing-source-code/test-coverage/dart-test-coverage) |
| 6 | **SonarQube Cloud ücretsiz plan:** herkese açık projeler sınırsız sayıda ve boyutta; özel projeler en fazla 50.000 satır; en fazla 5 kişi; **yalnızca ana dal analizi** ve **hedefi ana dal olan Pull Request analizi**; Dart destekleniyor | [Abonelik planları](https://docs.sonarsource.com/sonarqube-cloud/administering-sonarcloud/managing-subscription/subscription-plans), [ücretsiz katman duyurusu (Aralık 2024)](https://www.sonarsource.com/blog/the-new-sonarqube-free-tier-is-here/) |
| 7 | **Topluluk eklentisi:** özgün `insideapp-oss/sonar-flutter` SonarQube 7.9+ için yazılmış; SonarQube 2025.1'de eklentinin yüklenemediği bildirilmiş ([tartışma #248](https://github.com/insideapp-oss/sonar-flutter/discussions/248)) | GitHub |
| 8 | `lenerson/sonar-flutter`, Community Build 26.x için "modernize edilmiş" bağımsız bir kopya (`sonar-plugin-api 13.8.0.4399`, LGPL-3.0); **8 Eylül 2026'da başlatılmış, 0 yıldız, 0 fork**, orijinal geliştiricilerle ilgisi yok | [GitHub](https://github.com/lenerson/sonar-flutter) |
| 9 | Developer Edition için **ücretsiz değerlendirme lisansı** isteği var (satış temsilcisi aktive eder); öğrenci lisansı hakkında bir bilgi bulunamadı | [Sonar deneme sayfası](https://www.sonarsource.com/products/sonarqube/free-trial/) |

### Seçenekler

| Seçenek | Artı | Eksi | Güven |
| --- | --- | --- | --- |
| **A. SonarQube Cloud Free** | Resmi Dart desteği; kapsam LCOV ile; bizim repo herkese açık olduğu için ücretsiz; PR'lar `main`'e açıldığı için PR analizi uygun; hocanın istediği "SonarQube" | Bulut hizmeti (kod Sonar'a gider, kod zaten herkese açık); yalnızca `main` ve `main`'e PR analiz edilir | Yüksek (resmi dokümanlar) |
| B. Developer Edition deneme lisansı | Yerelde, Podman ile, resmi Dart desteği | Süreli; satış temsilcisi süreci; dönem boyunca yetmeyebilir | Orta |
| C. Topluluk eklentisi (`lenerson` kopyası) | Yerelde, Community ile Dart | 3 haftalık, yıldızsız bağımsız kopya; derste "harici paketin güvenilir ve güncel olduğundan emin ol" ilkesine aykırı risk; biz denemedik | Düşük |
| D. Yalnızca `dart analyze`, `flutter analyze`, `dart test --coverage` | Kurulum yok, hızlı | SonarQube puanı yok; hocanın alışkanlık beklentisi karşılanmaz | Yüksek (ama beklentiyi tam karşılamaz) |

### Öğrenci hesabı ve SonarQube benzeri araçlar

Soru: Öğrenci (edu) e-postasıyla kullanılabilecek, SonarQube'a benzer ve Dart destekleyen bir araç var mı? Bulgular (erişim: 30 Eylül 2026):

| Araç | Ne yapar | Dart | Öğrenci / ücretsiz durum | Not |
| --- | --- | --- | --- | --- |
| **SonarQube Cloud Free** | SonarQube'un bulut sürümü: kod kalitesi, güvenlik, kapsam, kalite kapısı | Var | Öğrenci hesabı gerekmez; herkese açık projeler ücretsiz ([plan](https://docs.sonarsource.com/sonarqube-cloud/administering-sonarcloud/managing-subscription/subscription-plans)) | Hocanın kullandığı araçla aynı ürün ailesi |
| **Codacy** | Kalite platformu | Var (`dartanalyzer`, `flutter_lints`, `lints` paketleri) ([dokümantasyon](https://docs.codacy.com/getting-started/supported-languages-and-tools/)) | Açık kaynak projeler için ücretsiz; öğrenciye özel indirim bulunamadı | Dart taraması `dartanalyzer` kuralları; kapsam desteği Dart için doğrulanmadı |
| **DeepSource** | Kod inceleme ve analiz | Topluluk analizörü olarak `dart-analyze` ([dokümantasyon](https://docs.deepsource.com/docs/languages/community)); CI'da çalışır, SARIF gönderir | Açık kaynak için ücretsiz; Ocak 2020'de GitHub Student Pack teklifi duyurulmuş ([duyuru](https://deepsource.com/blog/deepsource-gh-education)) ama **şu anki paket sayfasında görünmedi** | Öğrenci teklifinin sürdüğü doğrulanmadı |
| **Codecov** | Kapsam takibi ve rozeti | LCOV ile Dart kapsamı için uygun (doğrulanmadı) | **GitHub Student Developer Pack:** "herkese açık ve özel depolarda ücretsiz erişim" ([paket](https://education.github.com/pack)) | Kalite değil kapsam aracı |
| **CodeScene** | Kod sağlığı ve davranışsal analiz | Dart desteği doğrulanmadı | **GitHub Student Developer Pack:** özel GitHub depoları için ücretsiz öğrenci hesabı | Denemek için değerli ama Dart bilinmiyor |
| JetBrains (öğrenci lisansı) | IDE'ler | Kodlama aracı | **GitHub Student Developer Pack:** yıllık yenilenen ücretsiz abonelik | Qodana (kalite aracı) ve Dart desteği doğrulanmadı |
| DCM (Dart Code Metrics) | Dart'a özel kalite ve metrik aracı | Var | **Ücretsiz sürümü kaldırıldı**, yalnızca ücretli ([duyuru](https://dcm.dev/blog/2023/06/06/announcing-dcm-free-version-sunset/)) | Öğrenci indirimi bilgisi bulunamadı |

**Öğrenci e-postasının kazandırdığı:** GitHub Student Developer Pack'e (GitHub Education üzerinden doğrulanmış öğrenci durumuyla) başvurulabilir: GitHub Pro, Codecov, CodeScene, JetBrains vb. Sunulan teklifler değişebilir; başvuru sırasında kontrol edilmeli. Bir `.edu` e-postasının paketi otomatik açacağı garanti değildir, GitHub'ın doğrulaması gerekir. Sonar için öğrenci hesabına gerek yok.

**Değerlendirme:** Codacy ve DeepSource Dart için çoğunlukla `dartanalyzer` kurallarını sarar; yani yerelde `dart analyze` ile aynı şeyi bulut arayüzünde gösterirler. SonarQube'un Dart analizörü Sonar'ın kendi kural setidir ve hocanın kullandığı ürün ailesidir. Bu yüzden **SonarQube Cloud birincil, yerel `dart analyze` tamamlayıcı**; **Codecov** kapsam rozeti için isteğe bağlı bir ekstra olabilir.

### Karar (öneri) — 30 Eylül 2026 araştırması (tarihsel)

Karşılaştırma matrisi ve gerekçeler: [ADR-02](../adr/02-kalite-araci-sonarqube-cloud.md).

**A + D birlikte (isteğe bağlı: Codecov ile kapsam rozeti):** Yerelde her commit'te `dart analyze`, `flutter analyze` ve `dart test --coverage`; kod reposu GitHub'da açılınca **SonarQube Cloud Free** ile Dart taraması ve kapsam. Yerel Community sunucusu yalnızca `secrets`, `docker`, `yaml` taraması için kalır (isteğe bağlı).

- Hocaya sorulacak: SonarQube Cloud kabul mü, yoksa yerel SonarQube mu bekleniyor? *(30 Eylül 2026 kaydı, tarihsel; hoca yanıtı doğrulanmadı.)*
- Doğrulanmadı: Cloud'un ücretsiz planı bu repo için gerçekten kurulup Dart taramasının çalıştığı; kod olmadığı için henüz denenemez. *(30 Eylül kaydı; sonradan kuruldu ve doğrulandı — yukarıdaki "Araç durumu".)*
- Kod reposu açılınca ilk iş: Cloud'da projeyi bağla, boş `sonar-project.properties` ile taramayı doğrula.

## Ölçülen metrikler

| Metrik | Anlam |
| --- | --- |
| Bug | Yanlış çalışmaya yol açabilecek hata |
| Vulnerability | Güvenlik açığı (ör. SQL Injection) |
| Security Hotspot | Gözden geçirilmesi gereken güvenlik riski |
| Code Smell | Bakımı zorlaştıran kötü koku (ör. sihirli sayı, uzun parametre listesi) |
| Cognitive Complexity | Kodun anlaşılma zorluğu (iç içe koşullar artırır) |
| Coverage | Testlerin çalıştırdığı kod yüzdesi |
| Duplication | Tekrarlanan kod yüzdesi |
| Teknik borç | Bulguları düzeltmek için tahmini süre |

## Tarama puanları

| Tarih | Commit | Araç | Bug | Vulnerability | Hotspot | Code Smell | Coverage | Duplication | Teknik borç | Not |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-10-24 | `2e99f72` (main) | SonarQube Cloud | 0 | 0 | 0 | 4 | %80,1 | %0,0 | 1 sa 5 dk | 96 dosya; eksik kapsam düzeltmesinden (#100, #102) sonraki ilk tam tarama. Önceki taramaların değerleri kaydedilmemişti |
| 2026-10-24 | `56cfed0` (main) | SonarQube Cloud | 0 | 0 | 0 | 4 | %80,9 | %0,0 | 1 sa 5 dk | 98 dosya; #105 ve #106 birleştikten sonra |
| 2026-11-24 | `4f3ece5` (main) | SonarQube Cloud | 0 | 0 | 0 | 5 | %87,3 | %0,0 | 1 sa 12 dk | 6.865 satır (ncloc). Değerler 6 Aralık'ta `api/measures/search_history` ile geriye dönük okundu; o günkü bulguların dağılımı API'den alınamıyor |
| 2026-12-06 | `8ea8218` (main) | SonarQube Cloud | 0 | 0 | 0 | 5 | %94,3 | %0,0 | 1 sa 12 dk | 7.624 satır; 6 Aralık'ta birleşen 12 PR'dan sonra. 24 Kasım-6 Aralık arasında `main` analizi yok, çünkü `main`'e PR girmedi. Kalite kapısı: geçti; güvenilirlik, güvenlik ve bakım puanları A |
| 2026-12-15 | `bd33f03` (main) | SonarQube Cloud | 0 | 0 | 0 | 6 | %95,1 | %0,0 | 1 sa 11 dk | Ara ölçüm (teslim adayından önce); 9,4 bin satır. Kalite kapısı: geçti; güvenlik, güvenilirlik ve bakım notları A; güvenlik noktası 0. Değerler 15 Aralık 22:30'da SonarCloud arayüzünden (Özet ve Sorunlar sayfaları) okundu; teknik borç, Sorunlar sayfasındaki toplam düzeltme çabasıdır. Son ölçüm 20 Aralık'ta teslim adayında |
| 2026-12-20 | `4d17cc1` (main) | SonarQube Cloud | 0 | 0 | 0 | 4 | %95,6 | %0,0 | 1 sa 1 dk | **Son ölçüm (teslim adayı).** 10.033 satır (ncloc). Kalite kapısı (Sonar way): geçti; güvenilirlik, güvenlik, bakım ve güvenlik incelemesi notları A. #357 ve #380 birleştikten sonraki son `main` analizi (19 Aralık 23:07). `main`'in ucu `52a3fb5` yalnız README'ye dokunuyor; onun analizi bir önceki satırda (23:07:26), değerler aynı. Değerler 20 Aralık 21:18'de SonarCloud API'sinden okundu (`api/measures/component`, `api/issues/search`, `api/qualitygates/project_status`, `api/project_analyses/search`). `v1.0.0-rc.1` etiketi bu ölçüm anında yoktu (doğrulanmadı: etiketin hangi commit'e atılacağı) |
| 2026-12-22 | `f40fd84` (main) | SonarQube Cloud | 0 | 0 | 0 | 0 | %95,8 | %0,3 | doğrulanmadı | Açık bulgu 0: bug, güvenlik açığı, kod kokusu ve güvenlik noktası yok; kalite kapısı OK. Son `main` analizi 21 Aralık 16:45 UTC (`f40fd84`; #402, #405 ve #407 sonrası). Değerler 22 Aralık'ta `api/measures/component` (`coverage`, `duplicated_lines_density`, `bugs`, `vulnerabilities`, `code_smells`, `security_hotspots`) ve `api/qualitygates/project_status` ile okundu. Teknik borç bu okumada alınmadı |

## Bulgu çözüm günlüğü

Bulgular toplu değil tek tek çözülür. Her bulgu için hangi yolun seçildiği kaydedilir: **kendim çözdüm**, **yapay zekaya anlattırdım ve kendim çözdüm**, **yapay zeka çözdü ve inceledim**.

| Tarih | Commit | Kural | Dosya | Yol | Süre | Ne öğrendim |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-10-24 | PR #103 | `javascript:S9383` (3 adet) | `web/js/reports-page.js` | Yapay zeka çözdü, CI ile doğrulandı | ~10 dk | Olay dinleyicilerinde "beklenmeyen" (fire-and-forget) promise niyeti `void` ile açıkça işaretlenir; aksi hâlde güvenilirlik puanı düşer |
| 2026-10-24 | `web/js/api.js` dalı `docs/90-yapay-zeka-kaydi` | `javascript:S7721` | `web/js/api.js` | Yapay zeka çözdü ve inceledim; 16 tarayıcı testi geçti, Sonar doğrulaması PR taramasında | ~5 dk | Dış kapsamı kullanmayan iç fonksiyon (`toResult`) modül düzeyine taşınır; her `createApiClient` çağrısında yeniden oluşturulmaz |

**Açık bulgular (2026-10-24):** 3 × `dart:S107` (çok parametreli kurucular, `packages/domain/lib/src/report/report.dart`) ve 1 × `javascript:S7721` (`web/js/api.js`, `toResult` dış kapsama taşınmalı). Kalite kapısını düşürmüyorlar (bakım notu); tek tek ele alınacak. `javascript:S7721` için düzeltme `docs/90-yapay-zeka-kaydi` dalında; birleşince kalan 3 × `dart:S107` olur (Sonar ile doğrulanmadı).

**Açık bulgular (2026-12-06):** 5 kod kokusu (`api/issues/search?types=CODE_SMELL&resolved=false`):

| Kural | Dosya | Karar |
| --- | --- | --- |
| `dart:S107` × 3 (12-13 parametre) | `packages/domain/lib/src/report/report.dart:40,106,203` | **Kabul edildi.** Bunlar `Report`'un özel kurucusu ve fabrika metotları; alanlar `final` ve adlandırılmış parametreyle geçiyor (AGENTS.md domain kuralı). Parametre nesnesine çevirmek, aynı alanları ikinci bir sınıfta tekrar eder ve yalnızca puan için karmaşıklık ekler |
| `dart:S3776` × 2 (bilişsel karmaşıklık 16 > 15) | `packages/server/lib/src/endpoint/report_creation_endpoint.dart:54`, `report_resolution_endpoint.dart:38` | **Düzeltildi (#182, 10 Aralık).** Döngüdeki metin okuma (`_readText`, `_readNote`) ve fotoğraf kaydetme (`_savePhoto`) yardımcı metotlara taşındı; davranış değişmedi, dört yeni test (`create_fieldOverMaxBytes_returns400AndDeletesPhoto`, `create_secondPhotoPart_isIgnored`, `resolve_noteTooLongAfterPhoto_returns400AndDeletesPhoto`, `resolve_secondPhotoPart_isIgnored`) bunu sabitliyor. PR #285 11 Aralık'ta birleşti. **Doğrulandı (12 Aralık):** SonarCloud'da `main` dalında `dart:S3776` kuralıyla açık bulgu 0 |

`javascript:S7721` (`web/js/api.js`) artık açık listede yok.

**Yeni bulgular (2026-12-14, SonarCloud arayüzü, `main`):** iki kod kokusu, #355 ile düzeltildi:

| Bulgu | Dosya | Çözüm |
| --- | --- | --- |
| İç içe üçlü ifade | `packages/app/lib/mobil/features/reports/data/report_json.dart:138` | Not üçlüsü ayrı değişkene alındı; davranışı `detail_resolutionWithoutNote_hasNullNote` testi sabitliyor |
| Üst düzey `await` tercih edilmeli | `web/js/detail-page.js:79` | `void start();` yerine `await start();` (sayfa ve testler betiği `type="module"` ile yükler) |

Aynı listede görünen 3 × `dart:S107` yukarıdaki gerekçeyle kabul edildi; SonarCloud'da "Accepted" diye işaretlenir.

**Kapsam dışlamaları (2026-12-06, `sonar-project.properties`):**
- `sonar.coverage.exclusions`: `packages/server/bin/bin.dart`, `packages/server/bin/server.dart`. `web/js/**` 13 Aralık'ta listeden çıkarıldı (#299): `web/tests/coverage.mjs`, testleri başsız Chrome'da koşup `coverage/web-lcov.info` üretiyor (yeni npm bağımlılığı yok).
- `sonar.exclusions`: üretilen kod, platform klasörleri ve `web/tests/**`. Not: `sonar.tests` `web/tests`'i test klasörü sayıyor, ama `sonar.exclusions` aynı klasörü dışlıyor; bu iki satır birbiriyle çelişiyor (doğrulanmadı: Sonar'ın hangisini önceliklendirdiği).
- Kapsamın %87,3'ten %94,3'e çıkmasının nedeni bu dışlamalar değil; dışlamalar 24 Kasım taramasında da vardı. Artış, 6 Aralık'ta birleşen testli PR'lardan geliyor.

**Açık bulgular (2026-12-15, ara ölçüm, `bd33f03`):** 6 kod kokusu; hepsi "Orta" önemde, engelleyici ya da yüksek bulgu yok (SonarCloud arayüzü, `main`, Durum: Açık ve Onaylandı):

| Bulgu | Dosya | Durum |
| --- | --- | --- |
| 13 parametre (`dart:S107`) × 3 | `packages/domain/lib/src/report/report.dart:40,106,203` | Kabul edildi (6 Aralık tablosu); SonarCloud'da henüz "Accepted" işaretli değil |
| İç içe üçlü ifade | `packages/app/lib/mobil/features/reports/data/report_json.dart:138` | #355 ile düzeltiliyor (PR #357, açık) |
| Üst düzey `await` tercih edilmeli | `web/js/detail-page.js:91` | #355 ile düzeltiliyor (PR #357, açık) |
| `.report-card` seçicisi ikinci kez tanımlanmış (ilk tanım 164. satırda) | `web/css/style.css:334` | Yeni: 15 Aralık'ta #371 ile geldi; sahibine bildirildi, karar bekliyor |

6 Aralık'taki 5 bulgudan 2 × `dart:S3776` kapandı (#285); 3 × `dart:S107` aynı dosya ve satırlarda duruyor. Yeni üç bulgunun kural anahtarı arayüzün liste görünümünde yoktu (doğrulanmadı).

**Açık bulgular (2026-12-20, son ölçüm, `4d17cc1`):** 4 kod kokusu, hepsi "Orta" (MAJOR); bug, açık ve güvenlik noktası yok (`api/issues/search?resolved=false`):

| Kural | Dosya | Durum |
| --- | --- | --- |
| `dart:S107` × 3 (13 parametre) | `packages/domain/lib/src/report/report.dart:40,106,203` | **Kapandı:** #405 ile parametreler değer nesnelerinde toplandı (21 Aralık); 22 Aralık okumasında açık bulgu 0 |
| `css:S4666` (`.report-card` seçicisi ikinci kez tanımlanmış, ilk tanım 164. satır) | `web/css/style.css:334` | **Kapandı:** #402 ve #407 ile tekrar eden kural birleştirildi (21 Aralık); 22 Aralık okumasında açık bulgu 0 |

**15 Aralık'taki üç yeni bulgunun kural anahtarları** (ara ölçümde "doğrulanmadı" yazılmıştı; 20 Aralık'ta API'den okundu):

| Kural | Dosya | Durum |
| --- | --- | --- |
| `css:S4666` | `web/css/style.css:334` | Açık (yukarıda) |
| `javascript:S7785` (üst düzey `await` tercih edilmeli) | `web/js/detail-page.js` | **Kapandı:** #357 ile, SonarCloud durumu `FIXED` (19 Aralık 23:07) |
| `dart:S3358` (iç içe üçlü ifade) | `packages/app/lib/mobil/features/reports/data/report_json.dart` | **Kapandı:** #357 ile, SonarCloud durumu `FIXED` (19 Aralık 23:07) |

15 Aralık'tan bu yana: 6 bulgudan 2'si kapandı, yeni bulgu yok; teknik borç 1 sa 11 dk'dan 1 sa 1 dk'ya indi (kalan 3 × 20 dk + 1 dk). Kapsam %95,1'den %95,6'ya çıktı; #380 web JS'i kapsam ölçümüne kattı (`web` %98,0).

## Sonar ayarı dışındaki dosyaların taraması (2026-12-25)

SonarCloud yalnızca `sonar-project.properties`'teki klasörleri tarar. `main` (`9a2e2af`) bu ayar olmadan yerel SonarQube Community 26.12.0.136340 ile, C# servisi de ayrıca SonarScanner for .NET 12.2.0 ile tarandı.

| Tarama | Güvenlik bulgusu | Düzeltmeden sonra |
| --- | --- | --- |
| Tüm depo | 6 | 0 |
| C# servisi | 3 (2'si yukarıdakilerle aynı) | 0 |

| Kural | Dosya | Değerlendirme ve çözüm |
| --- | --- | --- |
| `secrets:S6698`, `csharpsquid:S2068` | `DatabaseUrl.cs` | Şifre değil, örnek adres metni; metin değiştirildi |
| `secrets:S6698` | `.github/workflows/ci.yml` | Geçici CI veritabanının şifresi; adres `$PGPASSWORD` ile kuruluyor |
| `javascript:S5332` | `web/tests/coverage.mjs` | Ağa çıkmayan yer tutucu adres; `https` yapıldı |
| `xml:S5332` | `AndroidManifest.xml` | `usesCleartextTraffic="false"` eklendi (Android 8.1 ve öncesinde varsayılan açıktı) |
| `kotlin:S7204` | `build.gradle.kts` | Flutter release'te R8'i zaten açıyor; ayar açıkça yazıldı |

Sonar'ın göstermediği bir bulgu `dotnet list package --vulnerable` ile çıktı: `Microsoft.Bcl.Cryptography` 10.0.2 (CVE-2026-128145), 10.0.16'ya sabitlendi.

**Yerel taramada kapsam neden farklı çıkar:** Community sürümü Dart'ı taramaz. SonarCloud'da ölçülen 4.974 satırın 4.205'i Dart'tır; yerel tarama yalnızca web ve Python gibi kalan kısmı görür. Kapsam raporları da depoda tutulmaz, üretilmeden taranırsa kapsam %0 çıkar.

### SonarCloud kapsamının genişletilmesi ve kabul edilen bulgu (2026-12-25)

[#417](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/417) `sonar.sources`'a C# servisini, Android ana dosyalarını ve `.github/workflows`'u ekledi. Birleşince `main` taraması (`cdd3acc`) 19 yeni bulgu gösterdi, kalite kapısı ERROR, güvenlik notu C oldu; bulguların hepsi workflow dosyalarındaydı. Kapsamı genişletmenin yan etkisi bu kadar beklenmedikti; PR taramasında 0 görünmüştü, çünkü PR taraması yalnızca yeni kodu sayar.

[#419](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/419) bulguları şöyle gideriyor:

| Kural | Yer | Çözüm |
| --- | --- | --- |
| `githubactions:S7637` | 7 | Üçüncü taraf action'lar tam commit SHA'sına sabitlendi |
| `githubactions:S8550` | 6 | `flutter pub get --enforce-lockfile` |
| `githubactions:S8541` | 3 | `pip install --only-binary=:all:` |
| `githubactions:S8544` | 3 | **Bilinçli kabul edildi, düzeltilmedi** |

**S8544 (pip kurulumlarında sürüm kilidi/hash) kabul gerekçesi:** Çözümü `--require-hashes`, bunun için `requirements-dev.txt` ve `test/e2e/requirements.txt` dosyalarının `==` ve `--hash=sha256:` satırlarıyla yeniden yazılması gerekir. Bu dosyalar yalnızca CI'da test araçlarını kurar; üretim imajına girmez (`services/python-report-service/requirements.txt` ayrıdır). Teslim sonrası bu işe girmek, çalışan CI'ı kırma riskine değmez. Karar: lider (Hüseyin Emre), 25 Aralık 2026. SonarCloud'da bu bulgular "Accepted" olarak işaretlenmedi; işaretleme ayrıca yapılırsa buraya yazılır. Düzeltme sonrası kalan bulgu sayısı ve kapı durumu `main` taramasıyla doğrulanacak, o zamana kadar bu satırlar plan niteliğindedir.

## Özet (her hafta güncellenir)

| Hafta | Yeni bulgu | Çözülen | Kalan | Coverage |
| --- | --- | --- | --- | --- |
| 3 | 0 | 0 | 0 | - |
| 6 | 4 | 3 | 4 | %80,1 |
| 11 | doğrulanmadı | doğrulanmadı | 5 | %87,3 |
| 12 | doğrulanmadı | doğrulanmadı | 5 | %94,3 |
| 14 (ara, 15 Aralık) | 3 | 2 | 6 | %95,1 |
| 14 (son, 20 Aralık) | 0 | 2 | 4 | %95,6 |
