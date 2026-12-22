# Campus Report

<p align="center"><img src="proje-bilgileri/gorseller/campus-report-logo.jpg" alt="Campus Report logosu" width="120"></p>

[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme) [![Coverage](https://sonarcloud.io/api/project_badges/measure?project=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme&metric=coverage)](https://sonarcloud.io/summary/new_code?id=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme)

> **Kod kalitesi ve test kapsamı için not (hocaya ve projeyi tarayan araçlara):** Projenin çekirdeği ve mobil uygulaması **Dart** ile yazıldı. SonarQube Community Edition Dart'ı tanımadığı için yerel taramada Dart dosyaları analiz edilmez, kapsam da olduğundan düşük görünür. Dart dahil bütün analiz ve tam kapsam SonarQube Cloud'da görülür: **[SonarCloud özeti, `main` dalı](https://sonarcloud.io/summary/overall?id=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme&branch=main)**. Gerekçe: [ADR-02](proje-bilgileri/adr/02-kalite-araci-sonarqube-cloud.md).

> **Canlı demo: <https://194-62-52-90.sslip.io>**
>
> - **Web istemcisi** giriş ekranıyla açılır; görevli bildirimleri listeler, üstlenir, sonuç fotoğrafıyla çözer, detay ve fotoğrafları görür. Android uygulaması da aynı sunucuya bağlanır ([10. Kurulum ve çalıştırma](#10-kurulum-ve-çalıştırma)).
> - **Sağlık kontrolü:** <https://194-62-52-90.sslip.io/health> `OK` döner. API uçları (`/api/...`) giriş ister.
> - **Hesaplar:** canlıda örnek veri yüklenmez; hesaplar sunucuda açılır. Giriş bilgileri repoda tutulmaz, değerlendirme için ekipten istenir.
> - **Ortam:** Ubuntu 22.04 sanal sunucu (2 çekirdek, 4 GB), `compose.prod.yaml` ile Dart sunucusu, PostgreSQL 16, Python ve C# servisleri. HTTPS'yi Caddy sağlar (Let's Encrypt sertifikası).
> - **Güvenlik:** web trafiği için dışarıya yalnız Caddy (80, 443) açılır. Veritabanı iç ağdadır, sunucu ve servis portları yalnız sunucunun kendisine açıktır. Sunucu veritabanına kısıtlı hesapla bağlanır; sunucunun sırları sunucudaki `.env` dosyasında, GitHub Actions sırları (`CANLI_SSH_KEY`, `SONAR_TOKEN`) GitHub Secrets'tadır ([güvenlik](proje-bilgileri/06-security-and-privacy.md)).
> - **Güncelleme:** `main`'e giren her sürüm, CI yeşil bitince otomatik kurulur ([ADR-10](proje-bilgileri/adr/10-canliya-otomatik-dagitim.md)).

**Kampüs sorun bildirim sistemi.** Öğrenci kampüste gördüğü sorunu fotoğraf ve konumla bildirir, görevli "ilgileniyorum" diyerek üstlenir ve çözer, çözülünce öğrenciye sistemde haber gider.

*Yapay Zeka Destekli Yazılım Geliştirme dersi dönem projesi. Üyeler ve güncel roller: [Ekip](proje-bilgileri/10-ekip-ve-yol-haritasi.md#1-ekip).*

## Ekip ve çalışma düzeni

Proje ekiple, GitHub üzerinde branch ve Pull Request ile yürütülür. Ders cuma günleri; dönem 15 ders haftası, son teslim 23 Aralık 2026 ([teslim planı](proje-bilgileri/planlar/2026-11-24-teslim-plani.md)). Ekibe yeni katılan: [Başlangıç rehberi](proje-bilgileri/ekip/00-baslangic-rehberi.md).

Ekip sayısı, GitHub hesapları, roller ve kişisel planlar [ekip tablosunda](proje-bilgileri/10-ekip-ve-yol-haritasi.md#1-ekip) tutulur. Android istemci Flutter, web istemcisi `web/` içindeki HTML/JS uygulamasıdır; Flutter Web dondurulmuştur.

**Kurallar:** `main`'e doğrudan commit yok; her iş kendi branch'inde küçük PR ile gelir, en az bir kişi inceler. Herkesin her hafta en az bir PR’ı main’e birleşir; görev adımları ve güncel issue takvimi izlenir. Commit mesajı önekli ve Türkçe (`feat:`, `fix:`, `docs:`, `test:`). Şifre, token ve gerçek öğrenci verisi repo'ya girmez. Haftalık hedefler, kişi bazlı görevler ve takvim: [Ekip ve 15 haftalık yol haritası](proje-bilgileri/10-ekip-ve-yol-haritasi.md).

## İçindekiler

1. [Proje nedir?](#1-proje-nedir)
2. [Problem ve amaç](#2-problem-ve-amaç)
3. [Nasıl çalışır?](#3-nasıl-çalışır)
4. [Özellikler ve kapsam](#4-özellikler-ve-kapsam)
5. [Mimari](#5-mimari)
6. [Teknoloji yığını](#6-teknoloji-yığını)
7. [Domain modeli ve kurallar](#7-domain-modeli-ve-kurallar)
8. [API özeti](#8-api-özeti)
9. [Güvenlik ve gizlilik kararları](#9-güvenlik-ve-gizlilik-kararları)
10. [Kurulum ve çalıştırma](#10-kurulum-ve-çalıştırma)
11. [Test stratejisi](#11-test-stratejisi)
12. [Kod kalitesi](#12-kod-kalitesi)
13. [Geliştirme yöntemi ve Git akışı](#13-geliştirme-yöntemi-ve-git-akışı)
14. [Yapay zeka kullanımı](#14-yapay-zeka-kullanımı)
15. [Zorluklar ve çözümler](#15-zorluklar-ve-çözümler)
16. [Proje durumu ve yol haritası](#16-proje-durumu-ve-yol-haritası)
17. [Dokümantasyon haritası](#17-dokümantasyon-haritası)
18. [Lisans](#18-lisans)

## 1. Proje nedir?

| | |
| --- | --- |
| İsim | Campus Report |
| Tür | Ders projesi (canlı demo ve sunum için; üretim sistemi değil) |
| Ölçek | Tek kampüs, en fazla birkaç yüz kullanıcı |
| İstemci | Flutter (Dart) mobil; HTML/CSS/JS web (`web/`) |
| Sunucu | Dart (Shelf) |
| Veritabanı | PostgreSQL 16 |
| Geliştirme yaklaşımı | Önce spec, sonra feature branch ile küçük iterasyonlar |
| Ayrıntı | [Proje kapsamı ve amacı](proje-bilgileri/01-project-scope.md) |

## 2. Problem ve amaç

**Problem (varsayım).** Kampüste bir sorunla karşılaşan kişi (yanmayan bir lamba, kırık bir kapı) sorunu kime ve nereden bildireceğini bilmeyebilir. Bildirim çoğu zaman sözlü veya mesajla gider: kaydı, fotoğrafı ve konumu olmaz; görevli yerini bulmakta zorlanır; aynı işe birden fazla kişi gidebilir ya da kimse gitmez; bildiren kişi sorunun çözülüp çözülmediğini öğrenemez. Bu problem gerçek bir kurumun sürecine değil, ders için modellenen bir senaryoya dayanır.

**Amaç.** Sorunun bildirilmesinden çözülmesine kadar olan yolu **kayıt altına alınmış, izlenebilir ve tek sahipli** hale getirmek.

| Hedef | Nasıl karşılanır |
| --- | --- |
| Sorun net bildirilsin | Fotoğraf, kategori, açıklama ve kampüs içi konum zorunlu |
| Görevli yerini bilsin | Konum bildirimle birlikte kaydedilir |
| Aynı işe iki kişi gitmesin | Bir bildirimi aynı anda tek görevli üstlenir |
| Bildiren haberdar olsun | Çözülünce öğrenciye sistemde bildirim gider |
| Süreç izlenebilir olsun | Her durum değişimi kayıt altına alınır |
| Kişisel veri korunsun | EXIF temizleme, rol tabanlı erişim |

**Öğrenme hedefleri.** Yapay zeka ile geliştirmede çıktıyı okuyup doğrulamak (Vibe Coding değil Agentic Engineering); statik analiz ve Pull Request incelemesiyle kaliteyi ölçmek; katmanlı mimari, test edilebilirlik ve güncel dokümantasyon alışkanlığı kazanmak.

## 3. Nasıl çalışır?

1. Öğrenci giriş yapar, sorunun fotoğrafını çeker, konumu ve kategoriyi seçer, gönderir.
2. Sistem doğrular (konum kampüs içinde mi, fotoğraf jpeg/png ve 5 MB altında mı) ve bildirimi `Yeni` olarak kaydeder.
3. Görevli listeyi açar, bir bildirimi "ilgileniyorum" diyerek üstlenir; bildirim `Ustlenildi` olur, başkası üstlenemez.
4. Görevli sonuç fotoğrafı zorunlu olarak (isteğe bağlı notla) çözüldü işaretler.
5. Aynı işlemde, bildirimi açan öğrenciye "çözüldü" bildirimi oluşur.

```mermaid
stateDiagram-v2
    [*] --> Yeni
    Yeni --> Ustlenildi: görevli "ilgileniyorum" der
    Ustlenildi --> Cozuldu: üstlenen görevli çözüldü işaretler
    Cozuldu --> [*]: öğrenciye "çözüldü" bildirimi gider
```

Roller: **Student** (bildirim açar, kendi bildirimlerini görür) ve **Staff** (listeler, üstlenir, çözer).

## 4. Özellikler ve kapsam

**İlk sürümde olacaklar:**

- E-posta ve parola ile giriş, iki rol
- Fotoğraflı ve konumlu sorun bildirimi
- Görevlinin bildirimleri listelemesi, üstlenmesi, sonuç fotoğrafı zorunlu olarak çözüldü işaretlemesi
- Öğrenciye uygulama içi "çözüldü" bildirimi ve okunmamış sayısı
- Öğrencinin kendi bildirimlerini ve durumlarını görmesi

**İlk sürümde olmayacaklar:** push bildirimi, puan ve yorum, yeniden açma, kayıt ol ekranı (hesaplar seed veriden), yönetici paneli, otomatik atama, harita ısı görünümü, yapay zeka ile kategori önerisi, çoklu kampüs. Gerekçeler: [kapsam](proje-bilgileri/01-project-scope.md#6-kapsam).

**Bilinçli sadeleştirmeler (kapsam ve ölçek):** tek PostgreSQL veritabanı; dağıtık mikroservis ağı, mesaj kuyruğu ve önbellek yok. Python rapor servisi çekirdek API'ye tek yönlü bağlıdır, C# istatistik servisi veritabanını yalnızca okur; transaction gerektiren işler Dart çekirdeğinde kalır.

## 5. Mimari

### Bileşenler ve çağrı yönü

Oklar isteği başlatandan karşılayana doğrudur. Canlıda bütün istekler Caddy'den girer: `Caddyfile` yola bakıp isteği çekirdeğe ya da yan servislere yönlendirir, web dosyalarını da kendisi sunar. Bütün yazma işleri ve kimlik doğrulama Dart çekirdeğinde kalır; iki yan servis yalnızca okur ([ADR-04](proje-bilgileri/adr/04-cok-dilli-web-ve-servisler.md)). Paketler arasındaki oklar koddaki gerçek `import`'lardan çıkarıldı (graphify kod grafiği, 14 Aralık).

```mermaid
flowchart LR
    subgraph istemci["İstemciler"]
        mobil["Mobil<br/>Flutter · packages/app"]
        web["Web<br/>HTML/CSS/JS · web/"]
    end
    caddy["Caddy<br/>HTTPS, 6 MB sınırı, web/ dosyaları"]
    subgraph cekirdek["Dart çekirdeği (Shelf, :8080)"]
        server["server<br/>HTTP uçları, kimlik, hata eşleme"]
        application["application<br/>kullanım senaryoları"]
        domain["domain<br/>varlıklar ve kurallar"]
        infrastructure["infrastructure<br/>PostgreSQL ve dosya"]
        contracts["contracts<br/>sözleşme DTO'ları (JSON)"]
    end
    python["Python rapor servisi<br/>FastAPI · :8001"]
    csharp["C# istatistik servisi<br/>.NET"]
    db[("PostgreSQL 16")]
    files[("Fotoğraf klasörü<br/>FILES_DIR")]

    mobil -- "HTTPS, REST/JSON + JWT" --> caddy
    web -- "aynı adres, REST/JSON + JWT" --> caddy
    caddy -- "/api/*, /files/*, /health" --> server
    caddy -- "/api/reports/export*" --> python
    caddy -- "/api/stats/*" --> csharp
    python -- "GET /api/reports, isteğin JWT'si" --> server
    mobil --> contracts
    server --> contracts
    server --> application
    server --> domain
    server --> infrastructure
    application --> domain
    infrastructure --> application
    infrastructure --> domain
    infrastructure -- "parametreli SQL" --> db
    infrastructure --> files
    csharp -- "salt okunur SQL" --> db
```

`packages/app` ve `packages/server`, `campus_contracts` DTO'larını kullanır ([ADR-09](proje-bilgileri/adr/09-campus-contracts-teslim-sonrasi.md)). Yerel geliştirmede Caddy yoktur; istemci sunucuya doğrudan `:8080`'den bağlanır.

| Bileşen | Klasör | Ne yapar |
| --- | --- | --- |
| Mobil istemci | `packages/app` (`lib/mobil/`) | Öğrencinin bildirim açtığı, görevlinin üstlenip çözdüğü Flutter uygulaması |
| Web istemcisi | `web/` | Görevli için bildirim listesi, filtre ve sayfalama; bağımlılıksız HTML/CSS/JS |
| Caddy | `Caddyfile` (`compose.prod.yaml`, `https` profili) | HTTPS sertifikası, yola göre yönlendirme, `web/` dosyalarını sunma, 6 MB istek sınırı |
| Sunucu | `packages/server` | HTTP uçları, JWT doğrulama, rol kontrolü, hata eşleme; iş kuralı yazmaz |
| Application | `packages/application` | Kullanım senaryoları ve depo arayüzleri |
| Domain | `packages/domain` | Varlıklar, değer nesneleri, Rule 00-07; hiçbir pakete bağlı değil |
| Infrastructure | `packages/infrastructure` | PostgreSQL depoları ve fotoğraf dosyası gerçeklemeleri |
| Contracts | `packages/contracts` | İstemcinin ve sunucunun kullandığı yanıt DTO'ları (`dto.dart`); uygulama (`report_json.dart`) ve sunucu (`report_mapper.dart`) bunlara #305 ile bağlandı ([ADR-09](proje-bilgileri/adr/09-campus-contracts-teslim-sonrasi.md)) |
| Python rapor servisi | `services/python-report-service` | Çekirdek API'den görevli listesini okuyup CSV dışa aktarır; veri yazmaz |
| C# istatistik servisi | `services/rapor-istatistik` | Veritabanını salt okunur bağlantıyla okuyup sayıları ve CSV'yi verir; çekirdeğin JWT'sini aynı sırla doğrular |
| PostgreSQL 16 | `db/` | Tek veritabanı; şema `db/migrations/` içindeki SQL dosyalarıyla kurulur |

### Dart çekirdeğinin katmanları

Katmanlı mimari; bağımlılıklar içe doğru akar. Paket kuralları `test/architecture_test.dart` ile CI'da denetlenir.

```mermaid
flowchart LR
    server --> application
    server --> domain
    server --> infrastructure
    infrastructure --> application
    application --> domain
    infrastructure --> domain
```

| Katman | Sorumluluk |
| --- | --- |
| Domain | Varlıklar, değer nesneleri, iş kuralları; hiçbir katmana bağlı değil |
| Application | Kullanım senaryoları (servisler) ve depo arayüzleri (ör. `ReportRepository`) |
| Infrastructure | PostgreSQL depoları ve fotoğraf saklama (`LocalFileStorage`) |
| Server | HTTP endpoint'leri, kimlik doğrulama, hata eşleme |

Bildirim akışında bağımlılıklar arayüzle verilir (`ReportRepository`); bina, kullanıcı ve okundu bildirimi uçları ile giriş servisi infrastructure'daki depoları doğrudan kullanır (ayrıntı: mimari genel bakışın "Katmanlar" bölümü). Bağlama `packages/server/bin/server.dart` içinde yapılır. Zengin domain nesnesi: doğrulama `create` metodunda, geçersiz nesne oluşamaz. İlkeler: SOLID, Clean Code. Ayrıntı: [mimari genel bakış](proje-bilgileri/02-architecture-overview.md).

## 6. Teknoloji yığını

| Konu | Seçim | Durum |
| --- | --- | --- |
| İstemci | Flutter (Dart 3.13.0, Flutter 3.47.0) | Kabul |
| Sunucu | Dart (Shelf) | Kabul, [ADR-01](proje-bilgileri/adr/01-dart-backend-postgresql.md) |
| Python rapor servisi | FastAPI; çekirdek REST API'sinden raporları CSV dışa aktarır | Eklendi |
| Veritabanı | PostgreSQL 16 | Kabul |
| Veritabanı erişimi | `postgres` paketi, parametreli sorgu | Uygulandı |
| Şema yönetimi | Elle SQL dosyaları (`db/migrations/`); V1-V5 migration'ları yazıldı | Kabul |
| Test | Dart testleri; entegrasyon testi gerçek PostgreSQL ile | CI’da uygulanıyor |
| Konteyner | Podman + podman-compose **veya** Docker + Docker Compose | Kabul |
| Kod kalitesi | Yerelde `dart analyze`, `flutter analyze`, kapsam; PR'da SonarQube Cloud (ücretsiz plan) | Kabul, [ADR-02](proje-bilgileri/adr/02-kalite-araci-sonarqube-cloud.md); yerel Community'de Dart yok (doğrulandı); Cloud kuruldu ve tarama yeşil (12 Ekim 2026) |
| Dağıtım | VPS üzerinde compose, HTTPS | Lider 11 Aralık’ta canlı kurulumu doğruladı; kalan işler #236’da |

Gerçek paket sürümleri ilgili `pubspec.yaml` ve kökteki `pubspec.lock` dosyasında tutulur. Değişiklik geçmişi: [teknoloji değişiklikleri](proje-bilgileri/kayitlar/teknoloji-degisiklikleri.md).

### Çok dilli yüzeyler (neden?)

Hoca farklı bir mimari deneyip **nerede zorlandığımızı** görmek istiyor; ekip de kendi güçlü olduğu dilde çalışmak istiyor. Bu yüzden çekirdeği bozmadan kenarları çok dilli yaptık: **Dart/Shelf + PostgreSQL çekirdek kalır**; web istemcisi HTML/CSS/JS, bildirim/rapor için Python, dışa aktarma/istatistik için C# servisi eklenir. Transaction gerektiren işler (Rule 04) çekirdekte kalır. Karar, gerekçe, riskler ve geri dönüş planı: [ADR-04](proje-bilgileri/adr/04-cok-dilli-web-ve-servisler.md).

## 7. Domain modeli ve kurallar

Varlıklar: **User**, **Report** (aggregate root; **Photo** ve **Location** değer nesneleri), **Notification**, **StatusHistory**. Kodda domain sınıfı yalnızca `Report` ve değer nesneleridir; diğerleri tablo ve depo olarak durur.

| Kural | Özet |
| --- | --- |
| Rule 00 | Yalnızca Staff üstlenir ve çözüldü işaretler |
| Rule 01 | Student yalnızca kendi bildirimlerini ve haberlerini görür |
| Rule 02 | Bir bildirimi aynı anda tek görevli üstlenir (`409`); veritabanında koşullu güncelleme |
| Rule 03 | Çözüldü işaretini yalnızca üstlenen görevli yapar |
| Rule 04 | Çözülünce öğrenciye bir kez bildirim; durum ve bildirim aynı işlemde yazılır |
| Rule 05 | Yalnızca diyagramdaki durum geçişleri geçerli |
| Rule 06 | Kampüs dışı konumda bildirim oluşturulmaz. Uygulandı: bilinmeyen bina `422 BUILDING_NOT_FOUND`, kampüs sınırı dışındaki konum `422 OUTSIDE_CAMPUS` (#292) |
| Rule 07 | Fotoğraf jpeg/png, en fazla 5 MB; dosya adını sunucu üretir; EXIF temizlenir |

Alan tabloları ve örnek veri: [domain tasarımı](proje-bilgileri/03-domain-design.md). Hikayeler ve kabul ölçütleri: [kullanıcı hikayeleri](proje-bilgileri/04-user-stories.md).

## 8. API özeti

Uçların metot ve rol tablosu ile hata sözleşmesi aynı [API tasarımı belgesinde](proje-bilgileri/05-api-design.md), makine tarafından okunabilir karşılığı [OpenAPI dosyasında](packages/server/openapi.yaml) tutulur. README ayrı bir endpoint tablosu çoğaltmaz.

Bu sözleşme giriş/yenileme/çıkış, kullanıcı, bina, bildirim ve durum geçmişi, öğrenci haberleri ve yetkili fotoğraf okuma uçlarını kapsar. Örnek istekler, yanıtlar ve `{error: {code, message, details}}` hata biçimi de aynı API belgesindedir.

## 9. Güvenlik ve gizlilik kararları

| Risk | Karar |
| --- | --- |
| Fotoğrafta kişi görünebilir | Ekranda uyarı: mobilde uygulandı ("Fotoğrafta kişi olmasın."); web istemcisinde yok |
| Fotoğraf dosyasında konum (EXIF) | Yüklemede temizlenir |
| Konum kişisel veridir | Yalnızca bildirim anında alınır; kampüs dışı konum `422 OUTSIDE_CAMPUS` ile reddedilir (#292) |
| Yetkisiz erişim | Rol tabanlı yetki, sunucu tarafında her endpoint'te |
| Spam | IP başına dakikada 100 istek, girişte dakikada 5 deneme |
| Zararlı dosya | Yalnızca jpeg/png, en fazla 5 MB, sunucu adı üretir |
| Gizli bilgi sızması | Sırlar `.env` ve GitHub Secrets'ta; repo'ya girmez |
| Parola | bcrypt, iş yükü 12 |
| SQL Injection | Yalnızca parametreli sorgu |
| Tarayıcıda XSS, çerçeveleme, adres sızması | Caddy her yanıta HSTS, `X-Content-Type-Options` ve `Referrer-Policy` ekler; web sayfalarına ayrıca `Content-Security-Policy` ve `X-Frame-Options` (`Caddyfile`, #363) |

**Canlı tarama:** [Mozilla Observatory](https://developer.mozilla.org/en-US/observatory/analyze?host=194-62-52-90.sslip.io), 15 Aralık 2026: **A+ (115/100)**, başarısız test 0. CSP eklenmeden önce B (75/100) idi (#363).

Tümü: [güvenlik ve gizlilik](proje-bilgileri/06-security-and-privacy.md). Demo ve testte yalnızca sahte veri kullanılır. Güvenlik açığı bildirimi ve politika: [SECURITY.md](SECURITY.md).

## 10. Kurulum ve çalıştırma

Sırasıyla: veritabanı, Dart sunucusu, ardından istemciler ve yan servisler. Veritabanı, sunucu, web istemcisi ve iki yan servis yerelde çalıştırılabilir; sunucu canlıda da çalışıyor (`https://194-62-52-90.sslip.io`). Mobil uygulama bu sunucuya `API_URL` ile bağlanır; adres verilmezse "Sunucu adresi verilmedi" ekranını açar.

**Gereksinimler**

| Araç | Sürüm |
| --- | --- |
| Dart | 3.13.0 veya üstü (`pubspec.yaml`: `^3.13.0`); sunucu imajı `dart:3.13.5` ile derlenir (`Dockerfile`) |
| Flutter | 3.47.0 |
| Konteyner | Podman + podman-compose **veya** Docker + Docker Compose |
| Git | 2.55.0 |

Herkes kendi ortamını kullanır; konteyner için **Podman veya Docker** serbesttir. Ayrıntı ve yeni geliştirici şablonu: [geliştirme ortamı](proje-bilgileri/07-development-environment.md).

**Podman kullanıyorsan.** `podman compose` bir compose sağlayıcısı ister; kurulu değilse `looking up compose provider failed` hatası verir. `podman-compose` paketini kur: Fedora'da `sudo dnf install podman-compose`, diğer sistemlerde `pip install podman-compose`. SELinux açık sistemlerde (Fedora, RHEL) veritabanı klasörü bağlamaları `:ro,z` etiketiyle yazılıdır (`compose.yaml`, `compose.prod.yaml`); etiket olmazsa veritabanı `Permission denied` ile açılmaz. Hata ve SELinux sorunu 24 Kasım canlı testinde (Podman 5, podman-compose 1.6.0; #167) görüldü; kurulum komutları ve `:z` düzeltmesi Windows ve Docker'da denenmedi, SELinux'lu bir sistemde doğrulanmadı.

**Veritabanı (PostgreSQL 16)**

```bash
cp .env.example .env        # değişkenleri doldur, şifreyi değiştir
flutter pub get             # kökte (workspace): Dart ve Flutter bağımlılıkları
podman compose up -d        # veya: docker compose up -d
```

PostgreSQL `localhost:5440` adresinde açılır; `db/migrations/` içindeki SQL dosyaları ilk açılışta sırayla çalışır.

Not: Migration'lar yalnızca veri klasörü **boşken** (ilk açılışta) otomatik çalışır. Veritabanını daha önce kurduysan yeni bir migration'ı elle uygula:

```bash
podman compose exec -T db psql -U campus -d campus < db/migrations/V2__status_history_ilk_durum.sql
podman compose exec -T db psql -U campus -d campus < db/migrations/V3__email_buyuk_kucuk_harf_tekil.sql
podman compose exec -T db psql -U campus -d campus < db/migrations/V4__bildirim_tarih_indeksi.sql
podman compose exec -T db psql -U campus -d campus < db/migrations/V5__kural_kisitlari.sql
```

Sahte örnek veri (5 bina, 2 öğrenci, 2 görevli, 3 bildirim; parola `Demo.1234`):

Her örnek bildirimin geçmişi, bildiren kişi tarafından `created_at` anında yapılan boş durumdan `Yeni`'ye geçişle başlar. `001_ornek.sql` ve `002_demo.sql` yeniden çalıştırılabilir; mevcut satırlar korunur, eksik geçmiş geçişleri tamamlanır ve aynı geçiş tekrar eklenmez.

```bash
podman compose exec -T db psql -U campus -d campus < db/seed/001_ornek.sql
```

Sunum için demo verisi (001'in üstüne: 5 bina daha, 3 öğrenci, 1 görevli, 10 bildirim; ikisi birlikte yüklenirse `/api/buildings` 10 bina döndürür). Tarihler yükleme anına göredir; sunum günü yüklenirse bildirimler "bugün", "dün" görünür. İki kez çalıştırmak güvenlidir. Bildirimlerin örnek fotoğrafları `db/seed/demo-fotolar/` klasöründedir (gerçek fotoğraf değil, düz renkli "Demo fotoğrafı" resimleri):

```bash
podman compose exec -T db psql -v ON_ERROR_STOP=1 -U campus -d campus < db/seed/002_demo.sql
```

Docker kullanan, bu komutlarda `podman` yerine `docker` yazar.

Windows PowerShell `<` işaretini desteklemez (`RedirectionNotSupported` hatası verir). Komutu `cmd /c` içinde çalıştır:

```powershell
cmd /c "docker compose exec -T db psql -U campus -d campus < db\seed\001_ornek.sql"
cmd /c "docker compose exec -T db psql -v ON_ERROR_STOP=1 -U campus -d campus < db\seed\002_demo.sql"
```

**Demo verisi yalnızca kendi bilgisayarında ya da yerel ağdaki demoda kullanılır; canlı sunucuya (VPS) yüklenmez.** Demo hesaplarının parolası (`Demo.1234`) bu repoda açık yazıyor; herkese açık bir sunucuda bu parolayla görevli olarak girilebilirdi. Canlıda hesaplar `db/hesap/hesap-ekle.sql` ile ayrı parolalarla açılır (bkz. "Canlıda hesap açmak"). Yerel ağ demosunda (`compose.prod.yaml`) fotoğrafların uygulamada görünmesi için dosyaları sunucunun klasörüne kopyala:

```bash
docker compose -f compose.prod.yaml cp db/seed/demo-fotolar/. server:/data/files/
```

Canlıya yanlışlıkla yüklendiyse demo hesapları hemen silinir ya da parolaları değiştirilir.

**Veritabanı yedeği** (ör. demodan önce)

Yedek, veritabanının o anki halini tek dosyaya yazar; bir şey bozulursa o ana dönülür. Dosya konteynerin içinde oluşturulup dışarı kopyalanır; komutlarda `<` olmadığı için PowerShell'de `cmd /c` gerekmez.

```bash
# Yedek al: repo klasörünün bir üstüne campus-yedek.dump yazar
docker compose exec -T db pg_dump -U campus -d campus -Fc -f /tmp/campus-yedek.dump
docker compose cp db:/tmp/campus-yedek.dump ../campus-yedek.dump
docker compose exec -T db rm /tmp/campus-yedek.dump

# Geri yükle: yedekten sonra yapılan bütün değişiklikler silinir (önce sunucuyu durdur)
docker compose cp ../campus-yedek.dump db:/tmp/campus-yedek.dump
docker compose exec -T db pg_restore -U campus -d campus --clean --if-exists --single-transaction /tmp/campus-yedek.dump
docker compose exec -T db rm /tmp/campus-yedek.dump
```

- `-Fc`: PostgreSQL'in sıkıştırılmış yedek biçimi; `pg_restore` ile geri yüklenir.
- `--clean --if-exists`: geri yüklemeden önce tabloları silip yedekteki haliyle yeniden kurar.
- `--single-transaction`: geri yükleme yarıda hata verirse hiçbir şey değişmez.
- Yedekte kullanıcılar ve parola özetleri vardır: paylaşma, repoya koyma (`*.dump` zaten `.gitignore`'da).
- Yedek yalnızca veritabanıdır; yüklenen fotoğraflar diskte ayrı bir klasördedir, onlar ayrıca kopyalanır.
- Bu komutlar geliştirme veritabanı (`compose.yaml`) içindir. Canlı ortamdaki (`compose.prod.yaml`) veritabanı için her `docker compose` komutuna `-f compose.prod.yaml` eklenir; eklenmezse yedek yanlış veritabanından alınır.
- Docker Compose ile denendi; Podman ile doğrulanmadı (`compose cp` desteklenmezse `podman cp` kullanılır).

**Sunucu**

```bash
cd packages/server
set -a
source ../../.env
set +a
dart run bin/server.dart
# http://localhost:8080/health
```

Sunucu `.env` dosyasını kendisi yüklemez; `packages/server/bin/server.dart` yalnızca `Platform.environment` okur. `.env`'deki `DATABASE_URL` tek tırnak içinde olmalıdır (`.env.example`'daki gibi): adresteki `&` karakteri tırnaksız `source` ile komutu böler, değişken boş kalır ve sunucu "DATABASE_URL tanımlı olmalı" diyerek kapanır. Bash satırları temiz bir klonda (`.env.example`'dan kopyalanmış `.env` ile) 22 Aralık 2026'da yeniden sınandı. PowerShell karşılığı (doğrulanmadı):

```powershell
Get-Content ..\..\.env | Where-Object { $_ -match '^\s*[^#].*=' } | ForEach-Object {
  $ad, $deger = $_ -split '=', 2
  [Environment]::SetEnvironmentVariable($ad.Trim(), $deger.Trim().Trim("'"), 'Process')
}
dart run bin/server.dart
```

Sunucuyu konteynerde çalıştırmak için `docker compose -f compose.prod.yaml up -d --build` kullanılır (aşağıdaki "Canlı ortam"); compose `.env` dosyasını kendisi okur.

Sunucu `DATABASE_URL`, `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `FILES_DIR` ve dört `CAMPUS_*` kampüs sınırı değeri tanımlı değilse günlüğe yazıp açılmaz (`.env.example`).

Web istemcisinin adresini `CORS_ORIGINS` ile açıkça izin listesine ekleyin; örneğin `http://localhost:8000`. Birden fazla adres virgülle ayrılır; yol veya sonda `/` yazılmaz. Boş ayarda tarayıcıdan farklı kaynaktaki API yanıtı okunamaz; `*` kabul edilmez. Üretim compose dosyası bu değişkeni sunucuya aktarır.

Çıkış, `POST /api/auth/logout` ile yenileme oturumunu iptal eder. Erişim JWT'si kalan ömrü boyunca geçerlidir. Fotoğrafın MIME/imza eşleşmesi, 5 MB ve piksel sınırları ile hata biçimi [güvenlik belgesinde](proje-bilgileri/06-security-and-privacy.md) açıklanır.

**Python rapor dışa aktarma servisi**

Servis çekirdek API'den görevli rapor listesini okur; authorization belirtecini
çekirdeğe iletir ve sayfaları CSV olarak dışa aktarır. Bildirim veya rapor
verisini yazmaz. Servis sözleşmesi, filtreler, yerel test ve Docker adımları:
[Python servis dokümantasyonu](services/python-report-service/docs/service-contract.md).

```powershell
cd services\python-report-service
$env:CORE_API_BASE_URL = "http://localhost:8080"
$env:CORE_API_TIMEOUT_SECONDS = "10"
$env:CORE_API_PAGE_SIZE = "100"
$env:SERVICE_HOST = "127.0.0.1"
$env:SERVICE_PORT = "8001"
$env:SERVICE_HEALTHCHECK_HOST = "127.0.0.1"
$env:SERVICE_HEALTHCHECK_TIMEOUT_SECONDS = "2"
$env:REPORT_EXPORT_FILENAME = "reports.csv"
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-dev.txt
python -m app
```

Servis `http://localhost:8001/health` adresinde health check sunar. CSV dışa
aktarma isteği görevli access token'ı gerektirir.

**C# istatistik servisi**

Servis çekirdeğin veritabanını salt okunur bağlantıyla okur ve görevliye sayıları (`GET /api/stats/summary`) ve CSV'yi (`GET /api/stats/export.csv`) verir. Giriş adresi yoktur; çekirdeğin erişim belirtecini aynı sırla doğrular. Gerekenler: .NET SDK 10 ve çalışan veritabanı. Uçlar, sınırlar ve Docker adımları: [servis README'si](services/rapor-istatistik/README.md).

```powershell
cd services\rapor-istatistik
$env:DATABASE_URL = "postgres://<kullanici>:<parola>@localhost:5440/campus?sslmode=disable"
$env:JWT_ACCESS_SECRET = "<.env'deki JWT_ACCESS_SECRET>"
dotnet run --project src/RaporIstatistik
dotnet test   # veritabanı gerekmez
```

Yerel compose'daki PostgreSQL `5440` portunda açılır. Servis `GET /health` ile `200 { "status": "ok" }` döner. Testleri CI'da çalışıyor; C# servisi compose'a eklenmiştir ve `compose.prod.yaml`'da `servisler` profiliyle çalışır.

**Web istemcisi (HTML/CSS/JS)**

Web istemcisi derleme adımı gerektirmez; yalnızca statik bir sunucu yeter. ES modülleri `file://` üzerinden yüklenmez.

```bash
cd web
python -m http.server 8000
# tarayıcıda: http://localhost:8000   (testler: http://localhost:8000/tests/index.html)
```

- Sunucu adresi `web/js/config.js`'te seçilir: yerelde (düz HTTP ve bir port) aynı bilgisayarın `8080` portu, canlıda (HTTPS) web ile aynı adres. Yerelde web farklı porttan açıldığı için çekirdek yalnızca `.env`'deki `CORS_ORIGINS` listesindeki adreslere izin verir (`.env.example`'da `http://localhost:8000`); başka port kullanırsan o adresi `CORS_ORIGINS`'e ekleyip sunucuyu yeniden başlat.
- Seed'deki görevli hesaplarıyla giriş yapılır (parola `Demo.1234`); liste yalnızca görevliye açıktır.
- Ayrıntı ve sunucuyla sözleşme: [web README'si](web/README.md).

**Canlı ortam (sunucu + veritabanı konteynerde)**

VPS'te ya da demo bilgisayarında sunucu da konteynerde çalışır. `Dockerfile` sunucuyu tek dosyalık programa derler (imaj yaklaşık 17 MB, içinde kabuk ve kaynak kod yok, root olmayan kullanıcıyla çalışır). `compose.prod.yaml` veritabanını dışarıya açmaz; ona yalnızca sunucu ulaşır. Sunucu `docker stop` (SIGTERM) ya da Ctrl+C gelince yeni istek almayı bırakır, süren istekleri en çok 5 saniye bekler, veritabanı bağlantılarını kapatıp çıkar.

```bash
cp .env.example .env     # iki ayrı güçlü şifre yaz; şifrelerde @ : / ? # kullanma
docker compose -f compose.prod.yaml up -d --build
# http://localhost:8080/health
```

- İlk açılışta `db/prod/ilk-kurulum.sh` migration'ları sürüm sırasıyla uygular ve sunucu için kısıtlı bir veritabanı hesabı açar (`APP_DB_USER`, `APP_DB_PASSWORD`).
- `JWT_ACCESS_SECRET` ve `JWT_REFRESH_SECRET` `.env`'de tanımlı değilse compose başlamaz (en az 32 karakter, ikisi farklı; örnek üretim: `openssl rand -base64 48`).
- Sunucu bu hesapla bağlanır: tablolardaki veriyi okur ve yazar, ama tablo silemez, değiştiremez, yeni tablo açamaz. Yönetici hesabı (`POSTGRES_USER`) yalnızca migration için kullanılır.
- Sonradan eklenen bir migration yönetici hesabıyla elle uygulanır; yeni tablolara sunucu hesabının izni kendiliğinden verilir:
  `docker compose -f compose.prod.yaml exec -T db psql -U campus -d campus < db/migrations/V6__<ad>.sql` (yeni migration için örnek ad) (PowerShell'de `cmd /c "..."` içinde).

Fotoğraflar `files` adlı kalıcı diskte (`/data/files`) durur.

**HTTPS (isteğe bağlı, `https` profili)**

Sunucunun önüne Caddy konur: dışarıdan gelen istekleri şifreli (HTTPS) karşılar, `/`'da web istemcisini (`web/`) sunar, `/api/*`, `/files/*` ve `/health` isteklerini sunucuya iletir. Web ve API aynı adresten geldiği için CORS ayarı gerekmez; canlıdaki `.env`'de `CORS_ORIGINS` satırı boşaltılır. Ayarlar `Caddyfile`'dadır.

```bash
# .env: ALAN_ADI=kampus.example.com (alan adı bu bilgisayarın IP'sini göstermeli)
# SUNUCU_ADRESI varsayılanı 127.0.0.1: sunucunun 8080'i dışarıya kapalıdır, istekler yalnızca HTTPS'ten gelir
docker compose -f compose.prod.yaml --profile https --profile servisler up -d --build
# https://kampus.example.com/health
```

- Gerçek bir alan adında Caddy, Let's Encrypt sertifikasını kendisi alır ve yeniler; 80 ve 443 portlarının dışarıya açık olması gerekir. `ALAN_ADI=localhost` ise Caddy kendi yerel sertifikasını kullanır; tarayıcı uyarı verir, yalnızca deneme içindir.
- HTTP'ye gelen istek HTTPS'e yönlendirilir. 6 MB'tan büyük istek (Rule 07: fotoğraf en fazla 5 MB) sunucuya ulaşmadan reddedilir (413).
- Caddy ağda sabit bir adres alır (`172.29.77.2`) ve sunucuya `TRUSTED_PROXIES` olarak o adres verilir; sunucu `X-Forwarded-For` başlığına yalnızca oradan gelen istekte güvenir. Böylece istek sınırı her kullanıcı için ayrı sayılır (yoksa herkes tek IP görünür ve biri hatalı girişle herkesi kilitleyebilir). Bilgisayarda `172.29.77.0/24` başka bir ağla çakışıyorsa `compose.prod.yaml`'daki subnet, otomatik adres aralığı (`ip_range`), Caddy adresi ve `TRUSTED_PROXIES` birlikte değiştirilir; Caddy adresi `ip_range`'in dışında kalmalıdır (#295).
- Sunucunun `8080` portu varsayılan olarak yalnızca `127.0.0.1`'e açılır; HTTPS'i atlayıp doğrudan erişilemez. Profil verilmezse Caddy açılmaz ve sunucuya yalnızca o bilgisayardan `http://localhost:8080` ile ulaşılır. HTTPS olmadan yerel ağdan erişmek (demo) için `.env`'de `SUNUCU_ADRESI=0.0.0.0` yazılır; bu durumda trafik şifresiz gider. Canlı HTTPS kurulumu lider tarafından 11 Aralık’ta doğrulandı ([güncel durum](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257)).

**Canlıda hesap açmak**

Kayıt ekranı yok ve demo seed'i (`Demo.1234`) canlıya yüklenmez; hesaplar `db/hesap/hesap-ekle.sql` ile tek tek açılır. Parola komut satırına yazılmaz, `PAROLA` ortam değişkeninden okunur (en az 10 karakter). Rol `Student` ya da `Staff`. Betik ad (3-100 karakter), e-posta biçimi ve e-postanın daha önce kayıtlı olup olmadığını hesabı açmadan önce denetler; hata olursa parola ve parola özeti ne ekrana ne de veritabanı günlüğüne yazılır (`db/hesap/hesap-ekle-test.sh` bunu sınar).

```bash
read -rs PAROLA && export PAROLA
docker compose -f compose.prod.yaml exec -T -e PAROLA db psql -U campus -d campus \
  -v ad="Zeynep Demir" -v eposta=zeynep@kampus.edu.tr -v rol=Staff < db/hesap/hesap-ekle.sql
unset PAROLA
```

PowerShell'de (5.1 dahil): `$p = Read-Host -AsSecureString "Parola"; $env:PAROLA = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($p))`, sonra `Get-Content db\hesap\hesap-ekle.sql | docker compose -f compose.prod.yaml exec -T -e PAROLA db psql -U campus -d campus -v ad="Zeynep Demir" -v eposta=zeynep@kampus.edu.tr -v rol=Staff`, en sonda `Remove-Item Env:PAROLA`.

**VPS'e ilk kurulum (kontrol listesi)**

Yukarıdaki iki bölümün sırayla uygulanışı. Lider 11 Aralık’ta canlı HTTPS kurulumunu ve uçtan uca akışı doğruladı ([kurulum durumu](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633870700)); bu belge yeni bir kurulum/cihaz turu yapıldığını iddia etmez. Güncel dağıtım değişiklikleri ilgili issue’da izlenir.

1. **Alan adı.** DNS'te bir `A` kaydı VPS'in IP adresini göstersin. Alan adı yoksa Caddy gerçek sertifika alamaz; `ALAN_ADI=localhost` sertifikasına telefon güvenmez.
2. **Güvenlik duvarı.** Yalnızca SSH (22), 80 ve 443 açık olsun. 8080 ve veritabanı portu açılmaz.
3. **Docker ve compose eklentisi** kurulu olsun: `docker compose version`.
4. **Kod:** `git clone https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi.git`, klasöre gir.
5. **`.env`:** `cp .env.example .env`, sonra doldur:
   - `POSTGRES_PASSWORD` ve `APP_DB_PASSWORD`: iki farklı güçlü şifre (`@ : / ? #` yok).
   - `JWT_ACCESS_SECRET` ve `JWT_REFRESH_SECRET`: ayrı ayrı `openssl rand -base64 48`.
   - `ALAN_ADI`: 1. adımdaki alan adı. `SUNUCU_ADRESI` varsayılanda (`127.0.0.1`) kalsın.
   - `CAMPUS_SW_LAT`, `CAMPUS_SW_LNG`, `CAMPUS_NE_LAT`, `CAMPUS_NE_LNG`: kampüs dikdörtgeni. `.env.example`'daki değerler örnektir; gerçek kampüs sınırı doğrulanmadı. Eksikse sunucu açılmaz; canlı ortamın değerlerini lider girer.
6. **Başlat:** `docker compose -f compose.prod.yaml --profile https up -d --build`. CSV dışa aktarma da çalışacaksa `--profile servisler` ekle (`/api/reports/export` Caddy üzerinden Python servisine gider; servis açık değilse yanıt alınamaz).
7. **Denetle:** `docker compose -f compose.prod.yaml --profile https ps` (servisler ayakta) ve `curl https://ALAN_ADI/health` (yanıt `OK`). Açılmıyorsa: `docker compose -f compose.prod.yaml logs server caddy`.
8. **Binalar:** `docker compose -f compose.prod.yaml exec -T db psql -v ON_ERROR_STOP=1 -U campus -d campus < db/bina/binalar.sql`. Dosya yalnızca 5 binayı yükler; hesap veya bildirim eklemez. İki kez çalıştırmak güvenlidir. Koordinatlar örnek değeridir; gerçek kampüs doğrulanmamıştır.
9. **Hesaplar:** yukarıdaki "Canlıda hesap açmak" ile en az bir görevli ve bir öğrenci. Demo seed'i yüklenmez.
10. **Web:** tarayıcıda `https://ALAN_ADI/` giriş ekranını açmalı; görevli hesabıyla girince liste gelmeli. `.env`'de `CORS_ORIGINS` boş olmalı. `Caddyfile` değiştiyse `docker compose -f compose.prod.yaml restart caddy`.
11. **Fotoğraf kalıcılığı:** bir bildirim oluştur, `docker compose -f compose.prod.yaml restart server`, fotoğraf hâlâ açılıyor mu bak.
12. **Adresi paylaş:** demo adresini #174'e yorum olarak yaz; mobil uygulamanın cihaz turu bu adresle yapılacak.

**Güncelleme:** otomatiktir. `main`'e giren her sürüm CI yeşil bitince canlıya kurulur (aşağıda [CI/CD hattı](#cicd-hattı)). Elle güncellemek gerekirse `git pull`, ardından 6. adım. Yeni bir migration geldiyse yukarıdaki gibi yönetici hesabıyla elle uygulanır; otomatik dağıtım migration çalıştırmaz.

**Mobil istemci**

```bash
cd packages/app
flutter run --dart-define=API_URL=https://194-62-52-90.sslip.io   # canlı sunucu
```

**Hazır APK ve imajlar:** her GitHub sürümünde ([Releases](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/releases)) canlı sunucuya bağlanan `campus-report-<sürüm>.apk` bulunur. Dart sunucusu, Python ve C# servislerinin konteyner imajları [Packages](https://github.com/HuseyinEmreTech?tab=packages&repo_name=kampus-bildirim-sistemi) bölümündedir (`ghcr.io/huseyinemretech/...`). İkisini de `.github/workflows/yayin.yml` üretir (#361). APK debug anahtarıyla imzalıdır; başka makinede derlenmiş bir sürümün üzerine kurulmaz, önce eskisi kaldırılır.

`lib/main.dart` mobil kabuğu (`lib/mobil/main.dart`) açar. `API_URL` verilmezse uygulama "Sunucu adresi verilmedi" ekranını açar. Giriş, bildirimler, fotoğraflar ve bina listesi sunucudan gelir; hesaplar sunucuda açılmış olmalıdır (bkz. "Canlıda hesap açmak"). Erişim belirteci 15 dakikada dolar; uygulama 401 alınca yenileme belirteciyle bir kez yeniler ve isteği tekrarlar, yenileme de reddedilirse giriş ekranına döner. `lib/web/` altındaki Flutter Web kodu donduruldu (web yüzeyi `web/`); silinmesi teslim sonrasına bırakıldı (#222).

**Yapılandırma**

Sunucu ortam değişkenleri; örnek değerler `.env.example`'da.

| Değişken | Varsayılan | Açıklama |
| --- | --- | --- |
| `DATABASE_URL` | (yok) | PostgreSQL bağlantı adresi; havuz boyutu ve zaman aşımları adresin sonundaki ayarlarla verilir. Tanımlı değilse sunucu açılmaz |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | (yok) | Belirteç sırları; en az 32 karakter ve birbirinden farklı. Tanımlı değilse sunucu açılmaz |
| `PORT` | `8080` | Doğrudan `dart run` ile açılan sunucunun portu (0-65535). Testte `0`, işletim sisteminin boş port seçmesini sağlar; gerçek port başlangıç günlüğünde yazılır. Compose varsayılan 8080'i kullanır. |
| `FILES_DIR` | (yok) | Fotoğrafların saklanacağı klasör; tanımlı değilse sunucu açılmaz (canlıda `/data/files`) |
| `CAMPUS_SW_LAT`, `CAMPUS_SW_LNG`, `CAMPUS_NE_LAT`, `CAMPUS_NE_LNG` | (yok) | Kampüs sınırı dikdörtgeninin güneybatı ve kuzeydoğu köşeleri (Rule 06). Eksik ya da geçersizse sunucu açılmaz. Gerçek kampüs sınırı doğrulanmadı |
| `CORS_ORIGINS` | boş | Virgülle ayrılmış tam origin listesi (ör. `http://localhost:8000`); joker, yol ve sonda `/` kabul edilmez. Boşsa tarayıcıya çapraz kaynak izni verilmez; hatalı ayar sunucuyu başlatmaz. `.env.example`'da localhost adresleri yazılıdır; canlıda web ve API aynı adresten sunulduğu için boşaltılır |
| `LOGIN_RATE_LIMIT_PER_MINUTE` | `5` | Giriş ucunda IP başına dakikada deneme sayısı; pozitif tam sayı olmalı, geçersiz değerde sunucu açılmaz. Demo gününde `.env`'de artırılabilir; `compose.prod.yaml` bu değişkeni sunucuya aktarır |
| `TRUSTED_PROXIES` | boş | Sunucu bir ters proxy arkasındaysa proxy IP'leri, virgülle; istek sınırı gerçek istemci IP'sini buradan okur |

Doğrudan başlatılan sunucuda `PORT` tanımsızsa 8080 kullanılır. `compose.prod.yaml` konteyner içinde varsayılan 8080'i korur; bilgisayardan erişilen port `SERVER_PORT` ile değişir. Demo verisinin örnek fotoğrafları için yukarıdaki demo verisi adımına bak (`db/seed/demo-fotolar/`).

Ortam ayrıntısı: [geliştirme ortamı](proje-bilgileri/07-development-environment.md).

## 11. Test stratejisi

- **Birim testleri:** domain ve servisler, her kural için.
- **Entegrasyon testi:** gerçek PostgreSQL konteyneriyle, uçtan uca akış.
- **Yarış durumu testi:** iki görevli aynı anda üstlenmeye çalışınca yalnızca biri başarılı olur.
- **Sıfır veri testi:** sistem boşken listeler boş döner.
- **Geliştirme döngüsü:** Red, Green, Refactor. Test adlandırma: `Metot_Senaryo_BeklenenSonuc`.

Ayrıntı: [geliştirme süreci](proje-bilgileri/08-development-process.md#test).

**Tek paketin testi.** Paketin klasöründe `flutter test` (ya da `dart run test`); Flutter workspace'inde düz `dart test` `dart pub` çözümlemesinde takılıp çıkış 65 verir (temiz klonda `packages/domain` ile görüldü, 49 test geçti). Web testleri: `CHROME_PATH=<chrome yolu> node web/tests/coverage.mjs` (temiz klonda 75/75 geçti).

**Kapsam nasıl ölçülür.** `bash scripts/kapsam.sh` bütün Dart paketlerinin testlerini kapsamla koşar, tek bir `coverage/lcov.info` yazar ve paket paket satır kapsamını basar; Python servisinin kapsamı `services/python-report-service/coverage.xml`'e yazılır. SonarCloud işi (`.github/workflows/sonar.yml`) aynı betiği kullanır, yani Sonar'a giden LCOV dosyası yerelde de aynı yolla üretilir (Sonar yüzdeyi kendi satır sayımıyla hesaplar; küçük fark olabilir). Veritabanı testleri için önce `DATABASE_URL` tanımlanır ve migration'lar uygulanır (yukarıdaki "Veritabanı (PostgreSQL 16)"). Kapsam dışı bırakılan dosyalar `sonar-project.properties` içindeki `sonar.coverage.exclusions` satırındadır. Kodun çoğu Dart olduğu için SonarQube'un Dart desteği olmayan sürümüyle yapılan taramada kapsam düşük görünür ([ADR-02](proje-bilgileri/adr/02-kalite-araci-sonarqube-cloud.md)).

## 12. Kod kalitesi

Her kod commit'inden sonra statik analiz yapılır ve puanlar kayıt altına alınır. Bulgular toplu değil tek tek çözülür; her bulgu için izlenen yol kaydedilir.

| Ölçüt | Durum |
| --- | --- |
| SonarQube Cloud | Kuruldu; her push/PR'da tarama ve Quality Gate çalışıyor (12 Ekim 2026). Yerel Community Dart'ı taramıyor (doğrulandı) |
| SonarQube Dart desteği | SonarQube Cloud'da var; ücretsiz plan kullanılıyor ([araştırma](proje-bilgileri/kayitlar/sonarqube-puanlari.md#dart-desteği-araştırması-2026-09-30)) |
| Coverage | Ölçülüyor (SonarCloud, lcov). Güncel değer: [SonarCloud özeti, `main` dalı](https://sonarcloud.io/summary/overall?id=HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme&branch=main) |

Puanlar ve bulgu günlüğü: [SonarQube puanları](proje-bilgileri/kayitlar/sonarqube-puanlari.md).

## 13. Geliştirme yöntemi ve Git akışı

**Önce spec, sonra küçük iterasyonlar.** Waterfall değil: her commit sonrası tarama ve her PR'da inceleme, "en sonda test" mantığıyla çelişir.

**Feature branch mantığıyla geliştirme:**

- `main` doğrudan değiştirilmez; her zaman incelenmiş ve çalışır durumdadır.
- Her özellik, düzeltme veya doküman işi kendi branch'inde yapılır: `feature/<konu>`, `fix/<konu>`, `docs/<konu>`, `test/<konu>`.
- Küçük Pull Request, inceleme, birleştirme; branch silinir.
- Commit mesajları önek taşır: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`.
- **Her PR açıklaması bir kayıttır** (şablon: ne yapıldı, nasıl test edildi, yapay zeka kullanımı, doküman). Herkes kendi haftalık günlüğünü kendi plan dosyasına yazar: [kayıt sistemi](proje-bilgileri/10-ekip-ve-yol-haritasi.md#6-kayıt-sistemi).
- Haftalık düzenli commit; toplu son gece push'u yoktur.

### CI/CD hattı

Her değişiklik aynı yoldan geçer: dal, PR, otomatik kontroller, inceleme, `main`, canlı.

```mermaid
flowchart LR
    dal["Dal + commit<br/>(yerel kancalar)"] --> pr["Pull Request"]
    pr --> ci["CI işleri<br/>(paralel)"]
    ci --> onay["İnceleme + onay"]
    onay --> main["main<br/>(squash)"]
    main --> ci2["CI yeniden<br/>(main'de)"]
    ci2 -- "hepsi yeşil" --> cd["Canlıya dağıtım"]
    cd --> vps["VPS: git pull,<br/>compose up, /health"]
```

**1. Yerelde (commit ve push öncesi).** `bash scripts/hook-kur.sh` ile kurulan üç kanca çalışır: `.githooks/pre-commit` → `gorev-kontrol.sh staged` (sır/kişisel dosya taraması, `print` ve `default` yasağı, SQL uyarısı, değişen Dart dosyalarında biçim; `main`'e doğrudan commit engeli); `.githooks/commit-msg` → `gorev-kontrol.sh mesaj` (commit mesajı kuralı); `.githooks/pre-push` → `gorev-kontrol.sh dal` (dal adı, commit mesajları, önce test kuralı, günlük rapor uyarısı, kod kuralları ve biçim; `main`'de çalışmaz). Hata varsa commit/push olmaz; `--no-verify` kullanılmaz.

**2. CI (her PR'da ve `main`'e her push'ta).** İşler GitHub Actions'ta paralel koşar:

| İş | Ne doğrular |
| --- | --- |
| `kontrol` | `dart format`, `dart analyze --fatal-infos`, mimari test, Dart ve Flutter testleri, ADR/doküman betikleri, compose ve canlı güncelleme betiği testleri |
| `E2E (PostgreSQL 16)` | Gerçek veritabanı ve Docker'daki sunucuyla HTTP kabul testleri (pytest) |
| `PostgreSQL ve HTTP güvenlik` | Gerçek sunucuya karşı güvenlik başlıkları, CORS izin listesi, çıkıştan sonra yenileme belirtecinin geçersiz olması; ayrıca infrastructure paketinin tam testi |
| `Infrastructure PostgreSQL (3 paralel koşu)` | Veritabanı testleri üç kez; atlanan test varsa hata |
| `Python report service`, `C# rapor-istatistik`, `Web testleri` | Yan servisler ve web istemcisi (pytest, `dotnet test`, başsız Chrome) |
| `sonar` | Kapsamla testler ve SonarQube Cloud taraması; sonuç `SonarCloud Code Analysis` olarak gelir |
| `Görev adımları` | Yalnız PR'da: PR başlığı, yapay zeka beyanı, adım kanıtı, önce test commit'i |

**3. Birleştirme.** `main` korumalıdır: doğrudan push yok, en az bir onay ve kod sahibi onayı, yalnızca squash. Birleşme için zorunlu kontroller `SonarCloud Code Analysis`, `C# rapor-istatistik` ve `Web testleri`dir. Kurallar: [geliştirme süreci](proje-bilgileri/08-development-process.md).

**4. CD (canlıya otomatik dağıtım).** `main`'deki CI koşusu başarıyla bitince `.github/workflows/canli.yml` başlar ([ADR-10](proje-bilgileri/adr/10-canliya-otomatik-dagitim.md)):

- **Güvenlik:** GitHub sunucuya `CANLI_SSH_KEY` sırrındaki anahtarla bağlanır. Sunucunun parmak izi workflow dosyasına sabitlenmiştir. Anahtar sunucuda `command=` ile kısıtlıdır: yalnızca `scripts/canli-guncelle.sh` çalıştırabilir, kabuk açamaz.
- **Betiğin işi:** GitHub yalnızca CI'ı geçen commit'in SHA'sını gönderir. Betik bu SHA'nın `main`'de olduğunu denetler, kilit alır (iki dağıtım aynı anda koşmaz), sunucudaki kodu tam o commit'e ileri sarar (`git merge --ff-only <sha>`), `docker compose ... up -d --build` ile kurar, `Caddyfile` değiştiyse Caddy'yi yeniden başlatır, `/health` 200 dönene kadar bekler. Sağlık denetimi geçmezse iş kırmızı biter.
- **Elle tetikleme:** Actions sekmesinden "Canlıya dağıtım" → "Run workflow" (ör. sunucudaki `.env` değişince). Yalnızca `main`'den çalışır.
- **Sınırlar:** migration otomatik uygulanmaz; geri alma elle yapılır (önceki commit'e dönüp yeniden kurmak).

## 14. Yapay zeka kullanımı

Yapay zeka geliştirme, test ve inceleme sırasında araç olarak kullanıldı. Aşağıdaki kayıtlar PR beyanlarından derlendi. Model ve skill adı kaydedilmemişse doğrulanmadı olarak gösterildi.

| Araç ve model | Kim, ne için | Skill ve kanıt |
| --- | --- | --- |
| Claude Code, Sonnet 5.5 ve Opus 5.5 | Hüseyin Emre, proje dokümanı ve mimari plan | Skill PR'da belirtilmemiş. [PR #14](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/14) |
| Claude Code; Opus 5.5 (68 PR), Sonnet 5.5 (20 PR), 76 PR'da yalnızca "Claude" | Ertuğrul 50, Yusuf 40, Çağdaş 39, Hüseyin Emre 23, Murat 6 birleşmiş PR'da beyan etti: kod, test, doküman, inceleme | En sık skill `gorev-kontrol`. Kişi başı sayım ve yöntem: [araç kullanımı](proje-bilgileri/kayitlar/skill-ve-arac-kullanimi.md) |
| OpenCode, DeepSeek V4 Pro / V4.1 Flash ve GLM-5.3 Flash | Hüseyin Emre, Sonar kapsamı, PR inceleme ve süreç | Araç günlüğünde systematic-debugging ve github-code-review. [PR #104](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/104), [PR #158](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/158), [PR #251](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/251) |
| OpenCode, Kimi K2.7 Code (`kimi-k2.7-code`) | Hüseyin Emre, application use case ve kabul testleri | Skill adı belirtilmemiş. [PR #72](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/72), [PR #73](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/73) |
| GitHub Copilot / Copilot SDK, gpt-6-luna ve mai-code-2-flash | Müberra, web listesi ve Python CSV servisi | #129 ve #207'de skill yok. [PR #74](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/74), [PR #129](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/129), [PR #207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207) |
| Claude, Sonnet 5.5 (25 Ekim raporu); OpenAI Codex, GPT-6 | Kerem, E2E testleri, CI ve demo belgesi | Claude kullanımı [PR #132](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/132) ve [25 Ekim raporunda](proje-bilgileri/ekip/raporlar/KeremC23/2026-10-25.md) kayıtlı; model adı Sonnet 5.5 rapordan alınmıştır, Claude arayüzü kaydedilmemiştir. İlk teslimde skill yok; 29–30 Kasım düzeltmelerinde gorev-kontrol. [PR #257](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/257), [PR #258](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/258), [PR #204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204), [PR #206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206) |
| Gemini, model adı doğrulanmadı | Çağdaş, ilk sunucu iskeleti ve Sonar kurulumu | Hiçbir PR beyanında yok; tek kaynak [15 Ekim raporu](proje-bilgileri/ekip/raporlar/cagdas3307/2026-10-15.md) |
| Claude Code, Opus 5.5; OpenCode GO, DeepSeek V4.1 Flash | Hüseyin Emre, teslim denetimi | gorev-kontrol. [PR #251](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/251) |

Kaynaklar 12 Aralık 2026'da birleşmiş 206 PR'ın beyanından yeniden sayıldı; 14 PR'da (hepsi Hüseyin Emre'nin) beyan yok. Kimi beyanı #72/#73 ile doğrulandı. Cursor araç kullanımı için kişi/model/iş beyanı bulunamadı; aramadaki “cursor” sayfalama terimi araç kullanımı sayılmadı. Gemini’nin model sürümü eski kayıtta yoktur. Kayıtlı olmayan sürüm ve skill adları tahmin edilmedi.

Çalışma ilkeleri: yapay zekaya proje bağlamı verilir (gereksiz karmaşıklık üretmesin); küçük parçalar istenir; çıktının özeti ve varsayımları önce okunur; sır ve kişisel veri prompt'lara girmez; anlaşılmayan kod projeye alınmaz; yapay zekanın yazdığı test ve ADR taslak sayılır.

Her Skill'in **ne olduğu, neden var olduğu ve projede neden kullanıldığı** [Skill kataloğunda](proje-bilgileri/kayitlar/skill-katalogu.md); haftalık kullanım (hangi Skill, nerede, neden, sonuç) [kullanım günlüğünde](proje-bilgileri/kayitlar/skill-ve-arac-kullanimi.md). Ortam tarafından otomatik etkinleştirilen `ponytail` ve `using-superpowers` de orada belirtilmiştir. Diğer: [yapay zeka kullanımı](proje-bilgileri/09-ai-usage.md).

## 15. Zorluklar ve çözümler

Yapılan hatalar ve düzeltmeleri [hata kayıtlarında](proje-bilgileri/kayitlar/hata-kayitlari.md) tutulur. Şimdiye kadarki örnekler:

| Zorluk | Çözüm |
| --- | --- |
| Yapay zeka kaynakta olmayan bir bağlantı uydurdu | Yalnızca depodaki dosyalar kaynak alındı; her iddiaya kaynak yazılıyor |
| Katman diyagramında bağımlılık yönü ters yazıldı | Ders materyalindeki tanımla karşılaştırıp düzeltildi |
| Çıkarım, kural gibi sunuldu | "Ders söyledi" ile "çıkarım" ayrımı yazılıyor |
| Doküman bağlantıları kırıktı | Obsidian CLI taramasıyla bulundu ve düzeltildi |
| Kişisel notların herkese açık repo'da olma riski | Ayrı ve ignore edilen bir klasöre taşındı |

### Teknik zorluklar ve çözümleri

| Zorluk | Çözüm ve doğrulama |
| --- | --- |
| İki görevlinin aynı bildirimi üstlenmesi | Koşullu SQL güncellemesi ve yarış testiyle bir üstlenme başarılı, diğeri reddedilir. [PR #43](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/43) |
| Fotoğraftaki EXIF/GPS ve yön bilgisi | Görüntü çözülüp yeniden kodlanır, EXIF taşınmaz, görünen yön korunur. [PR #53](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/53) |
| Multipart yüklemenin belleği sınırsız kullanması | Akış okuma ve gövde boyutu sınırı eklenir, büyük istek 413 döner. [PR #118](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/118), [PR #124](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/124) |
| Yığın PR'ın tabanı silinince çocuğun kapanması | Birleşmeden önce bağımlı PR kontrolü ve ortak geçmiş denetimi eklendi. [PR #158](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/158) |
| Python CSV ile gerçek sunucunun place alanının farklı olması | Servisin düz place yanıtını okuması düzenlendi ve gerçek çekirdekle test edildi. PR 9 Aralık'ta birleşti. [PR #207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207) |
| Eksik detay ucunun yetki testini yanlışlıkla geçirmesi | Diğer öğrenci için 404 kontrolünden önce sahibin 200 yanıtı şart koşuldu. 30 Kasım revizyonunun Actions koşusunda 7/8 geçti; #216 (6 Aralık) ve #252 (9 Aralık) birleşti. [PR #206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206) |
| Dart kaynaklarının SonarCloud taramasından yanlışlıkla dışlanması | Fazla geniş `**/web/**` dışlaması kaldırıldı, `server.dart` taramaya eklendi; 78/83 dosya karşılaştırmasıyla eksikler bulundu. [PR #100](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/100) ve [Sonar kaydı](proje-bilgileri/kayitlar/sonarqube-puanlari.md) |
| Beş giriş sınırının E2E denemelerini kısıtlaması | Üretim varsayılanı 5 korundu; #257 ayarı başlangıçta doğrular, #204 CI işi 100 değerini Docker’a aktarır. İki PR da 9 Aralık'ta birleşti. [PR #257](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/257), [PR #204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204) |

## 16. Proje durumu ve yol haritası

**Proje tamamlandı (22 Aralık 2026).** Teslim sürümü `v1.0.0` GitHub Releases'te (APK ekli). Özellikler donduruldu; teslim 23 Aralık 2026 00:00. SonarCloud `main` dalında açık bulgu 0, kalite kapısı OK, kapsam %95,8 (22 Aralık 2026'da SonarCloud API'den okundu). Domain/Application, PostgreSQL, API, Android ve HTML/JS istemcileri `main`'de ve canlıdadır. Elle kabul turu 19 Aralık 2026'da kısmen yapıldı; canlıda denenemeyen satırlar ve ayrıntı [demo senaryosunda](proje-bilgileri/ekip/demo-senaryosu.md). Geçmiş işler ve sahipleri [11 Aralık teslim takviminde](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257).

| Tarih | Hedef / durum |
| --- | --- |
| 6 Aralık | Özellik dondurma; bundan sonra fix, test ve docs |
| 11 Aralık | Lider canlı HTTPS sunucusunu uçtan uca doğruladı; web’in aynı adresten sunulması (#324) ve kampüs sınırının sunucuya bağlanması (#292) 12 Aralık'ta birleşti |
| 13–15 Aralık | İnceleme düzeltmeleri ve kalan kod PR’larının açılması |
| 17 Aralık | Kod PR’larının birleşmesi ve demo senaryosunun hazırlanması hedefi |
| 18 Aralık | VPS üzerinde ortak prova ve gerçek cihaz kabul turu hedefi |
| 20 Aralık | Teslim adayı |
| 21–22 Aralık | Son kontrol, v1.0.0 etiketi ve GitHub adresinin gönderilmesi |
| 23 Aralık 00:00 | Son teslim |

Ekip ve ilk haftaların tarihsel planı: [yol haritası](proje-bilgileri/10-ekip-ve-yol-haritasi.md). Gerçek ilerleme: [haftalık kayıtlar](proje-bilgileri/haftalik/00-haftalik-index.md). Sunumun ikinci tarihi ve biçimi doğrulanmadı; yazılı ölçütte en fazla 25 dakika esas alınır ([teslim planı](proje-bilgileri/planlar/2026-11-24-teslim-plani.md)).

## 17. Dokümantasyon haritası

Tüm dokümanlar `proje-bilgileri/` klasöründedir; nasıl inceleneceği ve kimin nereden başlayacağı: [vault rehberi](proje-bilgileri/README.md), doküman listesi: [`00-index.md`](proje-bilgileri/00-index.md). Klasör [Obsidian](https://obsidian.md) vault'u olarak da açılabilir; bağlantılar standart Markdown olduğu için GitHub'da da çalışır.

| Grup | Dosyalar |
| --- | --- |
| Tasarım | [Kapsam](proje-bilgileri/01-project-scope.md), [Mimari](proje-bilgileri/02-architecture-overview.md), [Domain](proje-bilgileri/03-domain-design.md), [Hikayeler](proje-bilgileri/04-user-stories.md), [API](proje-bilgileri/05-api-design.md), [Güvenlik](proje-bilgileri/06-security-and-privacy.md), [Ortam](proje-bilgileri/07-development-environment.md), [Süreç](proje-bilgileri/08-development-process.md), [AI kullanımı](proje-bilgileri/09-ai-usage.md), [Ekip ve yol haritası](proje-bilgileri/10-ekip-ve-yol-haritasi.md), [Kod mimarisi ve korumalar](proje-bilgileri/11-kod-mimarisi-ve-korumalar.md) |
| Kararlar | [ADR-01](proje-bilgileri/adr/01-dart-backend-postgresql.md), [ADR-02](proje-bilgileri/adr/02-kalite-araci-sonarqube-cloud.md), [ADR-03](proje-bilgileri/adr/03-katmanli-mimari-ve-tek-dil.md), [ADR-04](proje-bilgileri/adr/04-cok-dilli-web-ve-servisler.md), [ADR-05](proje-bilgileri/adr/05-web-yuzeyi-html-js.md), [ADR-06](proje-bilgileri/adr/06-demo-ve-canli-ortam.md), [ADR-07](proje-bilgileri/adr/07-squash-ve-yigin-pr.md), [ADR-08](proje-bilgileri/adr/08-durum-gecisi-sql-atomik.md), [ADR-09](proje-bilgileri/adr/09-campus-contracts-teslim-sonrasi.md), [ADR-10](proje-bilgileri/adr/10-canliya-otomatik-dagitim.md), [ADR şablonu](proje-bilgileri/adr/00-adr-template.md) |
| İzleme | [Haftalık](proje-bilgileri/haftalik/00-haftalik-index.md), [Başlangıç rehberi](proje-bilgileri/ekip/00-baslangic-rehberi.md), [Teknoloji değişiklikleri](proje-bilgileri/kayitlar/teknoloji-degisiklikleri.md), [Hata kayıtları](proje-bilgileri/kayitlar/hata-kayitlari.md), [SonarQube puanları](proje-bilgileri/kayitlar/sonarqube-puanlari.md), [Araç kayıtları](proje-bilgileri/kayitlar/skill-ve-arac-kullanimi.md) |

Doküman kuralı: dokümanlar her Pull Request'te güncellenir; ADR'lar silinmez. Depo düzeyi dosyalar: [SECURITY.md](SECURITY.md) (güvenlik politikası), [LICENSE](LICENSE).

## 18. Lisans

MIT, bkz. [LICENSE](LICENSE).
