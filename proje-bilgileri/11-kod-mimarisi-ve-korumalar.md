---
title: Kod Mimarisi ve Korumalar
durum: Onaylandı
son-guncelleme: 2026-12-22
---

# Kod Mimarisi ve Korumalar

← [İndeks](00-index.md)

Bu doküman kodun **nasıl bölündüğünü** ve kuralların **insan dikkatine değil araçlara** nasıl emanet edildiğini anlatır. Amaç: ekipte kim ne yazarsa yazsın, mimariyi bozan ya da iş kuralını çiğneyen kod `main`'e giremesin. Katmanların anlamı: [Mimari genel bakış](02-architecture-overview.md). Kurallar: [Domain tasarımı](03-domain-design.md#kurallar-rules). İş bölümü: [Ekip ve yol haritası](10-ekip-ve-yol-haritasi.md).

## 1. Repo yapısı

Tek repo, Dart **pub workspace** (tüm paketler tek `pub get` ile çözülür, tek `pubspec.lock`).

```text
kampus-bildirim-sistemi/
├── pubspec.yaml                 # workspace kökü: paket listesi, ortak geliştirme bağımlılıkları
├── analysis_options.yaml        # ortak analiz kuralları
├── AGENTS.md                    # yapay zeka araçlarına verilen proje kuralları (herkes için)
├── CLAUDE.md                    # yalnızca AGENTS.md'yi içeri alır
├── .github/                     # CI, CODEOWNERS, PR ve issue şablonları
├── .githooks/                   # görev kontrolü kancaları (scripts/hook-kur.sh ile kurulur)
├── db/migrations/               # elle yazılan SQL dosyaları (sıra numaralı)
├── db/seed/                     # sahte örnek veri
├── db/prod/                     # canlı veritabanının ilk kurulumu (migration + kısıtlı hesap)
├── db/hesap/                    # canlıda tek hesap ekleme betiği
├── compose.yaml                 # PostgreSQL (yerel geliştirme ve entegrasyon testi)
├── compose.prod.yaml            # canlı ortam: db, sunucu; https ve servisler profilleri
├── Dockerfile                   # çekirdek sunucunun imajı
├── Caddyfile                    # HTTPS ve istek sınırı (compose.prod.yaml, https profili)
├── scripts/                     # görev, doküman, ADR, compose ve kapsam kontrolleri
├── packages/
│   ├── domain/                  # campus_domain
│   ├── application/             # campus_application
│   ├── contracts/               # campus_contracts
│   ├── infrastructure/          # campus_infrastructure
│   ├── server/                  # campus_server
│   └── app/                     # campus_app (Flutter, Android)
├── services/                    # Dart dışı yan servisler (ADR-04)
│   ├── rapor-istatistik/        # C# .NET 10: istatistik ve CSV; veritabanını salt okunur okur
│   └── python-report-service/   # Python FastAPI: CSV dışa aktarma; çekirdeğe HTTP ile bağlanır
├── web/                         # HTML/JS web istemcisi (görevli listesi, üstlenme, çözme)
├── test/
│   ├── architecture_test.dart   # mimari koruma testi (import ve bağımlılık kontrolü)
│   ├── e2e/                     # gerçek sunucuya karşı HTTP kabul testleri (Python, pytest)
│   ├── security/                # gerçek HTTP güvenlik kabulü
│   └── veri/                    # demo seed yükleme betiği (Python)
└── proje-bilgileri/             # dokümantasyon
```

## 2. Paketler ve izinli bağımlılıklar

| Paket | Klasör | Neyi içerir | Hangi paketlere bağlanabilir | Sahibi |
| --- | --- | --- | --- | --- |
| `campus_domain` | `packages/domain` | Varlıklar, değer nesneleri, enum'lar, kurallar (Rule 00-07), `Result` tipi (`core/result.dart`), domain hataları | **Hiçbiri** (yalnızca Dart çekirdeği; `dart:io` yasak) | Hüseyin Emre |
| `campus_application` | `packages/application` | Kullanım senaryosu servisleri, repository arayüzleri (`ReportRepository`), uygulama hataları (`AppError`); fotoğraf saklama arayüzü yoktur, `LocalFileStorage` `infrastructure` içindedir | `campus_domain` (`dart:io` yasak) | Hüseyin Emre |
| `campus_contracts` | `packages/contracts` | API yanıt DTO'ları (JSON) ve testleri; uygulama (`report_json.dart`) ve sunucu (`report_mapper.dart`) bunları kullanır ([ADR-09](adr/09-campus-contracts-teslim-sonrasi.md)) | **Hiçbiri** (`dart:io` yasak) | Hüseyin Emre |
| `campus_infrastructure` | `packages/infrastructure` | PostgreSQL repository'leri, dosya depolama, EXIF temizleme | `campus_domain`, `campus_application`, dış paketler | Ertuğrul Pekdemir |
| `campus_server` | `packages/server` | Shelf endpoint'leri, kimlik doğrulama ara katmanı, parola hash (`password_hasher.dart`), hata eşleme, `bin/server.dart` (tek bağlama noktası) | Hepsi | Çağdaş Kemal Ağca |
| `campus_app` | `packages/app` | Flutter ekranları, API istemcisi | **Yalnızca** `campus_contracts` ve onaylı Flutter paketleri (`flutter`, `flutter_localizations`, `cupertino_icons`, `geolocator`, `flutter_secure_storage`, `image_picker`, `http`) | Yusuf Ekenel (mobil), Fatma Müberra Yener (web) |

> Dart dışı yan servisler `packages/` altına girmez; `services/` altında kendi diliyle durur (ADR-04). Bu servislerde Dart paket kuralları geçerli değildir; kural: veritabanına yalnızca okuma, çekirdeğin belirteci dışında giriş yolu olmaması, kişisel veri taşımama. İki servis çekirdeğe farklı bağlanır:
>
> - **Python** (`python-report-service`): veritabanına dokunmaz; çekirdeğe HTTP ile bağlanır ve gelen `Authorization` başlığını olduğu gibi iletir, yetkiyi çekirdek denetler.
> - **C#** (`rapor-istatistik`): veritabanını doğrudan okur (Npgsql, `services/rapor-istatistik/src/RaporIstatistik/StatsSource.cs`); bağlantı sunucunun kısıtlı hesabıyla ve `default_transaction_read_only=on` ile açılır (`DatabaseUrl.cs`). JWT'yi çekirdekle aynı `JWT_ACCESS_SECRET` ile kendisi doğrular (`Program.cs`).

```mermaid
flowchart LR
    server --> application
    server --> infrastructure
    server --> domain
    infrastructure --> application
    infrastructure --> domain
    application --> domain
    server --> contracts
    app --> contracts
```

Düz ok, kodda kullanılan bağımlılıktır.

Neden `contracts` ayrı: uygulamayı yazanlar domain sınıflarına hiç erişemez, iş kuralını ekranda yeniden yazamaz. Uygulama yalnız `campus_contracts`'a bağlanabildiği için bu koruma bugün de geçerli. JSON biçimi tek yerde tanımlıdır: uygulama `lib/mobil/features/reports/data/report_json.dart`, sunucu `lib/src/mapper/report_mapper.dart` aynı DTO'ları kullanır. `openapi_test.dart` DTO alanlarının `openapi.yaml` şemasıyla aynı olduğunu, uçtan uca akışı HTTP kabul testleri (`test/e2e`) denetler ([ADR-09](adr/09-campus-contracts-teslim-sonrasi.md), #305).

## 3. Koruma katmanları

Her satır bir hata türünü kapatır. Hiçbiri "dikkatli olun" demez; hepsi ya derlemeyi ya CI'ı kırar.

| # | Koruma | Kapattığı hata | Nasıl çalışır |
| --- | --- | --- | --- |
| K1 | Paket bağımlılıkları | Katman ihlali | `domain` paketinin `pubspec.yaml`'ında bağımlılık yoktur; başka paketi import eden kod derlenmez |
| K2 | Mimari test (`test/architecture_test.dart`) | Katman ihlali, yanlış `pubspec` eklemesi, uygulama klasör ihlali | Her paketin `lib/` altındaki import'ları ve `pubspec.yaml` bağımlılıkları bölüm 2'deki tabloyla karşılaştırılır; `application`'ın dış paketi olamaz, `app` yalnızca bölüm 2'deki onaylı paketlere bağlanabilir, `domain`, `application`, `contracts` içinde `dart:io` aranır. `app/lib/` altında yalnız `mobil`, `web`, `ortak` klasörleri ve `main.dart` bulunabilir. Uymayan CI'ı kırar |
| K3 | Hataya kapalı domain | İş kuralı bozulması | Yapıcılar özel; nesne `Report.create(...)` (yeni kayıt) veya `Report.restore(...)` (depodan geri kurma, kural denetlemez) ile oluşur; alanlar `final`, setter yok; bellekteki nesnenin durumu yalnızca `assign`, `resolve` metotlarıyla değişir ve geçersiz geçişte hata döner. Üretimde kalıcı satırın geçişini koşullu SQL `UPDATE` yapar (bkz. bölüm 4 ve [ADR-08](adr/08-durum-gecisi-sql-atomik.md)) |
| K4 | `sealed` hata tipleri ve `switch` | Unutulan hata eşlemesi | Uygulama hataları `sealed class AppError` altındadır; sunucudaki eşleme `switch` ifadesidir. Yeni hata eklenip HTTP karşılığı yazılmazsa derleme hatası olur |
| K5 | Görev testleri | Kuralın yanlış anlaşılması | Kabul ölçütü için testler görevle birlikte önce kırmızı yazılır; sonra kodla yeşile çevrilir |
| K6 | CI | Bozuk kodun `main`'e girmesi | Her PR'da: biçim, `dart analyze --fatal-infos`, mimari test, tüm paketlerin testleri. Biri kırmızıysa birleştirme düğmesi kapalı. **"Biçim" adımı kaldırılamaz.** |
| K7 | `main` koruması | Git kaosu | Doğrudan push yok, PR zorunlu, 1 onay, CODEOWNER onayı, yeni commit gelince onay düşer, açık yorum varken birleşmez, doğrusal geçmiş (depo ayarında yalnızca squash açık), force-push ve silme kapalı; **zorunlu statü kontrolleri `SonarCloud Code Analysis`** (12 Ekim 2026'da kuruldu; commit `89c3659`, [ADR-02](adr/02-kalite-araci-sonarqube-cloud.md)), **`C# rapor-istatistik`** ve **`Web testleri`**. `enforce_admins` kapalı: yönetici `--admin` ile atlatabilir |
| K8 | `CODEOWNERS` | Çekirdeğe habersiz değişiklik | `.github/`, `packages/domain`, `packages/application`, `packages/contracts` ve `test/` değişirse @HuseyinEmreTech veya @ertrlpkdmr'nin onayı zorunlu (#302); `packages/app/lib/` genel satırı @yusufekenel, @muberrayener veya @HuseyinEmreTech'ten birini ister, platform alt satırları `lib/mobil/` için @yusufekenel + @HuseyinEmreTech, `lib/web/` için @muberrayener + @HuseyinEmreTech, `lib/ortak/` için üçünü listeler. `web/` için @yamanmurat761 + @HuseyinEmreTech, `services/python-report-service/` için @muberrayener + @HuseyinEmreTech, `services/rapor-istatistik/` için @Cagdas3307 + @HuseyinEmreTech, `packages/infrastructure/`, `packages/server/`, `db/`, `compose.yaml` ve `.env.example` kendi sahibi + @HuseyinEmreTech. Yalnız `sonar-project.properties`, `AGENTS.md`, `CLAUDE.md`, `pubspec.yaml` ve `analysis_options.yaml` tek sahiplidir (@HuseyinEmreTech) |
| K9 | Görev kartı (issue şablonu) | Kapsam dışına taşma | Her görevde: kabul ölçütü, dokunulacak dosyalar, **dokunulmayacak dosyalar**, bağlı testler |
| K10 | PR şablonu | Anlaşılmadan alınan AI kodu | Her PR'da "ne yaptım, AI'a ne sordum, neyi değiştirdim, hangi satırı anlatamıyorum" bölümleri; inceleyen en az bir "bu satır neden böyle?" sorusu sorar, yazar cevaplar |
| K11 | `AGENTS.md` | AI aracının mimariyi bozması | Ekipteki herkesin AI aracı aynı kural dosyasını okur: katman tablosu, yasaklar, test zorunluluğu, küçük parça kuralı |

### 3.1 Paylaşılan CI ve Sonar dosyaları

Bu dosyalar tüm ekibin ortak altyapısıdır. Bir görevin kapsamında değilse **dokunulmaz**; kapsamındaysa [`CODEOWNERS`](../.github/CODEOWNERS) gereği `.github/` için Hüseyin Emre veya Ertuğrul Pekdemir'in, tek sahipli dosyalarda (ör. `sonar-project.properties`) Hüseyin Emre'nin onayı gerekir. İhlali `main` korumasını kilitleyebilir.

- **`.github/workflows/sonar.yml` silinemez veya boşaltılamaz.** `main`'in zorunlu statü kontrolü olan `SonarCloud Code Analysis`'i üreten tek yerdir. Silinirse bu kontrol hiç üretilmez ve **PR, onay verilse bile birleşemez (BLOCKED kalır)**.
- **`sonar-project.properties` takımın SonarCloud projesine bağlıdır** (`HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme`). Kişisel proje anahtarı (`sonar.projectKey`, `sonar.organization`) yazılmaz; `sonar.sources` tüm paketleri kapsar ve `sonar.dart.lcov.reportPaths` korunur.
- **`.github/workflows/ci.yml`'deki "Biçim" adımı** (`dart format --output=none --set-exit-if-changed .`) kaldırılamaz. Biçim kuralını atlamak için adımı silmek yerine kodu biçimlendirin.
- **`packages/server/pubspec.yaml`**: paket adı `campus_server` ve bölüm 2'deki bağımlılıkları korunur; ad veya bağımlılıklar değiştirilmez.
- **Workspace'te tek `pubspec.lock`** vardır (kök dizin). Paket klasörüne ayrı `pubspec.lock` eklenmez.
- Sonar kapısı **"yeni kod kapsamı ≥ %80"** ister. Yalnızca `@Tags(['db'])` ile işaretli testlerle kaplanan kod, CI'da bu testler çalışmadığı için kapsam dışı kalır; kapsamı CI'da koşan birim testleriyle sağlayın.

### 3.2 `CODEOWNERS` nasıl çalışır

`.github/CODEOWNERS` bir **yolu bir kişiye bağlar**: o yola dokunan PR'ı o kişi onaylamadan `main`'e giremez. `main` korumasındaki `require_code_owner_reviews` bu yüzden genel bir onay değil, **o yolun sahibinin** onayını arar. GitHub, PR açılınca ilgili sahibi otomatik reviewer olarak ekler; kimse elle eklemez.

Satır biçimi: `<yol> <kullanıcı...>`.

- `/packages/domain/ @HuseyinEmreTech @ertrlpkdmr` — domain'e dokunmak Hüseyin Emre veya Ertuğrul Pekdemir onayı ister (#302).
- `/packages/app/lib/ @yusufekenel @muberrayener @HuseyinEmreTech` — uygulama kodu; genel satırın sahipleri mobil (Yusuf), web (Müberra) ve lider (Hüseyin Emre). Platform alt klasörleri (`lib/mobil/`, `lib/web/`, `lib/ortak/`) için aşağıdaki özel satırlar geçerlidir.
- Aynı satırda birden fazla sahip varsa, içlerinden **birinin** onayı yeterlidir.

Kim hangi yolun sahibi: `.github/CODEOWNERS`, [ekip ve yol haritası](10-ekip-ve-yol-haritasi.md) ve `AGENTS.md` paket sahipliği.

**Uygulama (`campus_app`) sahipliği neden paylaşımlı.** Mobil uygulama `packages/app/lib/` altındadır; web istemcisi Flutter değil, kökteki `web/` klasöründe HTML/JS'tir (ADR-05). Flutter'daki `lib/web/` donduruldu (#222), `packages/app/web/` klasörü yoktur. CODEOWNERS'ta genel `/packages/app/lib/` satırı Yusuf, Müberra ve Hüseyin Emre'yi listeler (`.github/CODEOWNERS:33`); altındaki platform satırları `lib/mobil/` için @yusufekenel + @HuseyinEmreTech, `lib/web/` için @muberrayener + @HuseyinEmreTech, `lib/ortak/` için üçünü listeler. GitHub son eşleşen satırı kullandığı için `lib/mobil/` altındaki bir dosya Yusuf veya Hüseyin Emre onayı ister; Müberra'dan onay gerekmez. Genel satır taşınmamış kök dosyaları (ör. `lib/main.dart`) kapsar. Bu **kurulumun gereğidir, hata değil**; "kendi kısmının dışına çıkma" değil, ortak kod tabanının sahiplik satırlarında toplanmasının sonucudur.

**Alan dışına taşmamak.** Görev kartındaki (K9) "dokunulmayacak dosyalar" listesine uyulur. Başka birinin sahiplendiği klasöre dokunmak ek onay gerektirir; kapsam dışına taşan PR (ör. sunucu/CI dosyaları) request-changes ile geri çevrilir.

**Karar (2026-10-15).** Ortak `lib/` yüzünden mobil bir PR'ın web sahibini zorunlu onaylayıcı olarak çağırmasını önlemek için `packages/app/lib/` platform bazında ayrılır:

- `lib/mobil/` — yalnız mobil (Android) kodu → @yusufekenel + @HuseyinEmreTech
- `lib/web/` — yalnız web kodu → @muberrayener + @HuseyinEmreTech
- `lib/ortak/` — iki platformun paylaştığı kod (modeller, ortak widget'lar) → @yusufekenel @muberrayener @HuseyinEmreTech

`CODEOWNERS`'ta özel satırlar genel `/packages/app/lib/` satırından **sonra** yazılır; GitHub son eşleşen satırı kullandığı için mobil dosya Yusuf veya Hüseyin Emre onayı, web dosya Müberra veya Hüseyin Emre onayı ister. Genel satır geçiş döneminde henüz taşınmamış dosyaları kapsar.

**Yedek sahip (2026-10-15; #302 güncellemesi).** `require_code_owner_reviews` yazarın kendi PR'ını onaylamasını kabul etmez. Tek sahipli bir alanda (ör. `packages/server/` → Çağdaş, `packages/infrastructure/` → Ertuğrul) yazar kendi PR'ı için onay bulamaz ve PR bypass'a kalır. Bunu bitirmek için alanlara **@HuseyinEmreTech ikinci (yedek) sahip** olarak eklendi; #302 ile `domain`, `application`, `contracts`, `test/` ve `.github/` için ikinci sahip **@ertrlpkdmr** oldu. Bugün yalnız `sonar-project.properties`, `AGENTS.md`, `CLAUDE.md`, `pubspec.yaml` ve `analysis_options.yaml` tek sahiplidir (@HuseyinEmreTech).

## 4. Domain'in hataya kapalı biçimi

Örnek, üstlenme kuralı (Rule 00, 02, 05): `Report.assign`, [`packages/domain/lib/src/report/report.dart:136`](../packages/domain/lib/src/report/report.dart). İmza `Result<Report, DomainError> assign({required UserId assigneeId, required Role role, required DateTime takenAt})`. Rol görevli değilse `Failure(InvalidRole())`, durum `Yeni` değilse `Failure(InvalidTransition())` döner; geçerliyse nesne değişmez, durumu `Ustlenildi` olan yeni bir `Report` ile `Success` döner. Çözme aynı biçimdedir (`resolve`, hemen altında). Bu metotlar kuralın belgesi ve testidir; üretimde aynı kural SQL'de uygulanır ([ADR-08](adr/08-durum-gecisi-sql-atomik.md)).

Kurallar:
- Domain hiçbir zaman istisna (exception) fırlatarak akış kontrol etmez; sonuç tipi döner.
- Domain saati kendisi okumaz; zaman `Clock` arayüzüyle verilir (testlerde sabit saat).
- Rule 02 ve Rule 03'ün **gerçekten uygulanan** hâli veritabanındadır: `UPDATE reports SET ... WHERE report_id = $1 AND assignee_id IS NULL AND status = 'Yeni'` (üstlenme), `... AND assignee_id = $2 AND status = 'Ustlenildi'` (çözme). Etkilenen satır 0 ise geçiş olmamıştır. Use case'ler `Report.assign` / `Report.resolve`'u çağırmaz, depoyu çağırır; domain metotları kuralın belgesi ve testidir. Gerekçe: [ADR-08](adr/08-durum-gecisi-sql-atomik.md).

## 5. Konum

GPS ile alınır; konum izni verilmezse **bina listesinden** seçilir.

| Kaynak | Uygulama ne gönderir | Sunucu ne yapar |
| --- | --- | --- |
| `gps` | `latitude`, `longitude`, `place` (yer tarifi, ör. "B Blok 2. kat") | Kampüs sınırı içinde mi diye kontrol eder (Rule 06); dışındaysa `422 OUTSIDE_CAMPUS` |
| `building` | `buildingId`, `place` | Binanın kayıtlı merkez koordinatını konum olarak yazar; bina listesi sunucudadır (`GET /api/buildings`) |

İstemciden gelen konuma güvenilmez: sınır kontrolü her zaman sunucuda yapılır. Kampüs sınırı ve bina listesi yapılandırma ve seed verisidir, koda gömülmez.

## 6. Test düzeni

| Tür | Nerede | Etiket | CI'da |
| --- | --- | --- | --- |
| Domain birim testleri | `packages/domain/test/` | - | Her PR |
| Servis testleri (sahte repository ile) | `packages/application/test/` | - | Her PR |
| Kabul testleri (görevle birlikte) | `packages/application/test/kabul/` | - | Her PR |
| Entegrasyon testleri (gerçek PostgreSQL) | `packages/infrastructure/test/` | `db` | PostgreSQL servis konteyneriyle (`infrastructure-db.yml` ve `ci.yml`) |
| Sunucu testleri (HTTP) | `packages/server/test/` | - | Her PR |
| Widget testleri | `packages/app/test/` | - | Her PR |
| Mimari test | `test/architecture_test.dart` | - | Her PR |
| HTTP kabul testleri (gerçek sunucu ve PostgreSQL) | `test/e2e/` (Python, pytest) | - | Her PR |
| Web istemcisi testleri | `web/tests/` (başsız Chrome) | - | Her PR |
| Yan servis testleri | `services/rapor-istatistik/tests/` (C#), `services/python-report-service/tests/` (Python) | - | Her PR |

Adlandırma: `metot_senaryo_beklenenSonuc` biçiminde açıklama, gövde Arrange / Act / Assert. Kapsam hedefi: `domain` ve `application` için %90, genel %70. SonarCloud kapısı ayrıca yeni kodda %80 ister (bölüm 3.1). Kapsam `scripts/kapsam.sh` ile ölçülür; SonarCloud işi de aynı betiği kullanır.

## 7. Bilinçli olarak eklenmeyenler

| Eklenmeyen | Neden |
| --- | --- |
| Durum yönetimi paketi (Riverpod, Bloc) | Ekranlar az ve basit; Flutter'ın kendi `ChangeNotifier` ve `ListenableBuilder`'ı yeter, öğrenme yükü azalır |
| Kod üretimi (`json_serializable`, `freezed`) | `fromJson`/`toJson` elle yazılır; üretilen kod yeni üyelerin anlatamayacağı satırlar demektir |
| ORM | Parametreli SQL okunur ve hocaya anlatılır; Rule 02 koşullu güncellemesi açıkça görünür |
| Bağımlılık enjeksiyonu paketi | Bağlama tek dosyada (`packages/server/bin/server.dart`) elle yapılır |

## 8. Doğrulanmayanlar

Doğrulananlar ve kalanlar ([teknoloji değişiklikleri](kayitlar/teknoloji-degisiklikleri.md)):

- Flutter paketinin pub workspace içinde çalıştığı: **doğrulandı** (2 Ekim 2026, Flutter 3.47.0; CI her PR'da `flutter test` koşuyor).
- Seçilen paketler `pubspec.yaml`'larda: sunucuda `shelf`, `shelf_router`, `bcrypt`, `dart_jsonwebtoken`; altyapıda `postgres`, `image` (EXIF temizleme). Güncellik ve bakım durumlarının pub.dev'de toplu kontrolü kayıtlı değil (doğrulanmadı).
- Konum ve kamera paketlerinin (`geolocator`, `image_picker`) Android 36 SDK ile uyumu: doğrulanmadı. Uygulama SDK sürümlerini Flutter'ın varsayılanından alır (`compileSdk = flutter.compileSdkVersion`).
