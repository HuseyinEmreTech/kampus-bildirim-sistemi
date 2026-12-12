---
title: Kod Mimarisi ve Korumalar
durum: Onaylandı
son-guncelleme: 2026-12-12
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
├── test/architecture_test.dart  # mimari koruma testi (import ve bağımlılık kontrolü)
├── AGENTS.md                    # yapay zeka araçlarına verilen proje kuralları (herkes için)
├── CLAUDE.md                    # yalnızca AGENTS.md'yi içeri alır
├── .github/                     # CI, CODEOWNERS, PR ve issue şablonları
├── db/migrations/               # elle yazılan SQL dosyaları (sıra numaralı)
├── db/seed/                     # sahte örnek veri
├── compose.yaml                 # PostgreSQL (yerel geliştirme ve entegrasyon testi)
├── packages/
│   ├── domain/                  # campus_domain
│   ├── application/             # campus_application
│   ├── contracts/               # campus_contracts
│   ├── infrastructure/          # campus_infrastructure
│   ├── server/                  # campus_server
│   └── app/                     # campus_app (Flutter, Android)
├── services/                    # Dart dışı yan servisler (ADR-04); çekirdeğe yalnızca HTTP ile bağlanır
│   ├── rapor-istatistik/        # C# .NET 10: salt okunur istatistik + CSV dışa aktarma
│   └── python-report-service/   # Python FastAPI: rapor dışa aktarma (incelemede)
└── proje-bilgileri/             # dokümantasyon
```

## 2. Paketler ve izinli bağımlılıklar

| Paket | Klasör | Neyi içerir | Hangi paketlere bağlanabilir | Sahibi |
| --- | --- | --- | --- | --- |
| `campus_domain` | `packages/domain` | Varlıklar, değer nesneleri, enum'lar, kurallar (Rule 00-07), domain hataları | **Hiçbiri** (yalnızca Dart çekirdeği; `dart:io` yasak) | Hüseyin Emre |
| `campus_application` | `packages/application` | Kullanım senaryosu servisleri, repository ve depolama arayüzleri, `Result` ve uygulama hataları | `campus_domain` (`dart:io` yasak) | Hüseyin Emre |
| `campus_contracts` | `packages/contracts` | İstemcinin okuduğu API yanıt sınıfları (JSON) | **Hiçbiri** (`dart:io` yasak) | Hüseyin Emre |
| `campus_infrastructure` | `packages/infrastructure` | PostgreSQL repository'leri, dosya depolama, EXIF temizleme, parola hash | `campus_domain`, `campus_application`, dış paketler | Ertuğrul Pekdemir |
| `campus_server` | `packages/server` | Shelf endpoint'leri, kimlik doğrulama ara katmanı, hata eşleme, `bin/main.dart` (tek bağlama noktası) | Hepsi | Çağdaş Kemal Ağca |
| `campus_app` | `packages/app` | Flutter ekranları, API istemcisi | **Yalnızca** `campus_contracts` ve Flutter paketleri | Yusuf Ekenel (mobil), Fatma Müberra Yener (web) |

> Dart dışı yan servisler `packages/` altına girmez; `services/` altında kendi diliyle durur ve çekirdeğe **yalnızca HTTP** ile bağlanır (ADR-04). Bu servislerde Dart paket kuralları geçerli değildir; kural: veritabanına yalnızca okuma, giriş doğrulaması çekirdekte (`JWT_ACCESS_SECRET`), kişisel veri taşımama.

```mermaid
flowchart LR
    server --> application
    server --> infrastructure
    server --> contracts
    infrastructure --> application
    infrastructure --> domain
    application --> domain
    app --> contracts
```

Neden `contracts` ayrı: uygulamayı yazanlar domain sınıflarına hiç erişemez, iş kuralını ekranda yeniden yazamaz. İstemcinin okuduğu JSON biçimi tek yerde tanımlıdır. Sunucu yanıtı kendi mapper'larıyla üretir; iki tarafın alan adı uyumunu derleyici değil E2E testleri (`test/e2e`) korur.

## 3. Koruma katmanları

Her satır bir hata türünü kapatır. Hiçbiri "dikkatli olun" demez; hepsi ya derlemeyi ya CI'ı kırar.

| # | Koruma | Kapattığı hata | Nasıl çalışır |
| --- | --- | --- | --- |
| K1 | Paket bağımlılıkları | Katman ihlali | `domain` paketinin `pubspec.yaml`'ında bağımlılık yoktur; başka paketi import eden kod derlenmez |
| K2 | Mimari test (`test/architecture_test.dart`) | Katman ihlali, yanlış `pubspec` eklemesi | Her paketin `lib/` altındaki import'ları ve `pubspec.yaml` bağımlılıkları bölüm 2'deki tabloyla karşılaştırılır; `domain`, `application`, `contracts` içinde `dart:io` aranır. Uymayan CI'ı kırar |
| K3 | Hataya kapalı domain | İş kuralı bozulması | Yapıcılar özel; nesne `Report.create(...)` (yeni kayıt) veya `Report.restore(...)` (depodan geri kurma, kural denetlemez) ile oluşur; alanlar `final`, setter yok; durum yalnızca `assign`, `resolve` metotlarıyla değişir ve geçersiz geçişte hata döner |
| K4 | `sealed` hata tipleri ve `switch` | Unutulan hata eşlemesi | Uygulama hataları `sealed class AppError` altındadır; sunucudaki eşleme `switch` ifadesidir. Yeni hata eklenip HTTP karşılığı yazılmazsa derleme hatası olur |
| K5 | Önceden yazılmış kabul testleri | Kuralın yanlış anlaşılması | Her kullanıcı hikayesinin testlerini Hüseyin Emre görevden önce yazar ve `@Tags(['bekliyor'])` ile işaretler. CI bu etiketi atlar. Görevi alan kişi testi yeşile çevirir ve etiketi kaldırır |
| K6 | CI | Bozuk kodun `main`'e girmesi | Her PR'da: biçim, `dart analyze --fatal-infos`, mimari test, tüm paketlerin testleri. Biri kırmızıysa birleştirme düğmesi kapalı. **"Biçim" adımı kaldırılamaz.** |
| K7 | `main` koruması | Git kaosu | Doğrudan push yok, PR zorunlu, 1 onay, CODEOWNER onayı, yeni commit gelince onay düşer, açık yorum varken birleşmez, doğrusal geçmiş (depo ayarında yalnızca squash açık), force-push ve silme kapalı; **zorunlu statü kontrolleri `SonarCloud Code Analysis`** (2 Ekim 2026'da kuruldu), **`C# rapor-istatistik`** ve **`Web testleri`**. `enforce_admins` kapalı: yönetici `--admin` ile atlatabilir |
| K8 | `CODEOWNERS` | Çekirdeğe habersiz değişiklik | `.github/`, `sonar-project.properties`, `packages/domain`, `packages/application`, `packages/contracts`, `test/`, `AGENTS.md`, `analysis_options.yaml` değişirse Hüseyin Emre'nin onayı zorunlu; `packages/app/lib/` değişirse @yusufekenel veya @muberrayener'in onayı zorunlu. `web/` için @yamanmurat761, `services/python-report-service/` için @muberrayener, `services/rapor-istatistik/` için @Cagdas3307. Her alanda **@HuseyinEmreTech yedek sahiptir** |
| K9 | Görev kartı (issue şablonu) | Kapsam dışına taşma | Her görevde: kabul ölçütü, dokunulacak dosyalar, **dokunulmayacak dosyalar**, bağlı testler |
| K10 | PR şablonu | Anlaşılmadan alınan AI kodu | Her PR'da "ne yaptım, AI'a ne sordum, neyi değiştirdim, hangi satırı anlatamıyorum" bölümleri; inceleyen en az bir "bu satır neden böyle?" sorusu sorar, yazar cevaplar |
| K11 | `AGENTS.md` | AI aracının mimariyi bozması | Ekipteki herkesin AI aracı aynı kural dosyasını okur: katman tablosu, yasaklar, test zorunluluğu, küçük parça kuralı |

### 3.1 Paylaşılan CI ve Sonar dosyaları

Bu dosyalar tüm ekibin ortak altyapısıdır. Bir görevin kapsamında değilse **dokunulmaz**; kapsamındaysa [`CODEOWNERS`](11-kod-mimarisi-ve-korumalar.md#3-koruma-katmanları) gereği Hüseyin Emre'nin onayı gerekir. İhlali `main` korumasını kilitleyebilir.

- **`.github/workflows/sonar.yml` silinemez veya boşaltılamaz.** `main`'in zorunlu statü kontrolü olan `SonarCloud Code Analysis`'i üreten tek yerdir. Silinirse bu kontrol hiç üretilmez ve **PR, onay verilse bile birleşemez (BLOCKED kalır)**.
- **`sonar-project.properties` takımın SonarCloud projesine bağlıdır** (`HuseyinEmreTech_Yapay-Zeka-Destekli-Yazilim-Gelistirme`). Kişisel proje anahtarı (`sonar.projectKey`, `sonar.organization`) yazılmaz; `sonar.sources` tüm paketleri kapsar ve `sonar.dart.lcov.reportPaths` korunur.
- **`.github/workflows/ci.yml`'deki "Biçim" adımı** (`dart format --output=none --set-exit-if-changed .`) kaldırılamaz. Biçim kuralını atlamak için adımı silmek yerine kodu biçimlendirin.
- **`packages/server/pubspec.yaml`**: paket adı `campus_server` ve bölüm 2'deki bağımlılıkları korunur; ad veya bağımlılıklar değiştirilmez.
- **Workspace'te tek `pubspec.lock`** vardır (kök dizin). Paket klasörüne ayrı `pubspec.lock` eklenmez.
- Sonar kapısı **"yeni kod kapsamı ≥ %80"** ister. Yalnızca `@Tags(['db'])` ile işaretli testlerle kaplanan kod, CI'da bu testler çalışmadığı için kapsam dışı kalır; kapsamı CI'da koşan birim testleriyle sağlayın.

### 3.2 `CODEOWNERS` nasıl çalışır

`.github/CODEOWNERS` bir **yolu bir kişiye bağlar**: o yola dokunan PR'ı o kişi onaylamadan `main`'e giremez. `main` korumasındaki `require_code_owner_reviews` bu yüzden genel bir onay değil, **o yolun sahibinin** onayını arar. GitHub, PR açılınca ilgili sahibi otomatik reviewer olarak ekler; kimse elle eklemez.

Satır biçimi: `<yol> <kullanıcı...>`.

- `/packages/domain/ @HuseyinEmreTech` — domain'e dokunmak Hüseyin Emre onayı ister.
- `/packages/app/lib/ @yusufekenel @muberrayener` — uygulama kodu; sahipleri mobil (Yusuf) ve web (Müberra).
- Aynı satırda birden fazla sahip varsa, içlerinden **birinin** onayı yeterlidir.

Kim hangi yolun sahibi: `.github/CODEOWNERS`, [ekip ve yol haritası](10-ekip-ve-yol-haritasi.md) ve `AGENTS.md` paket sahipliği.

**Uygulama (`campus_app`) sahipliği neden paylaşımlı.** Mobil ve web aynı Flutter kod tabanını kullanır; platforma özel Dart kodu aynı `packages/app/lib/` altındadır, `packages/app/web/` yalnızca web kabuğudur (index, ikon, manifest). Bu yüzden `lib/`'e dokunan her PR, `yusufekenel` veya `muberrayener`'den bir onay ister. Yazar kendi PR'ını onaylayamadığı için, PR'ı açan sahip değilse **diğer** sahip onaylar: örneğin Yusuf'un mobil PR'ını (`packages/app/lib/`'e dokunduğu için) web sahibi Müberra onaylar. Bu **kurulumun gereğidir, hata değil**; "kendi kısmının dışına çıkma" değil, ortak kod tabanının tek sahiplik satırında toplanmasının sonucudur.

**Alan dışına taşmamak.** Görev kartındaki (K9) "dokunulmayacak dosyalar" listesine uyulur. Başka birinin sahiplendiği klasöre dokunmak ek onay gerektirir; kapsam dışına taşan PR (ör. sunucu/CI dosyaları) request-changes ile geri çevrilir.

**Karar (2026-10-15).** Ortak `lib/` yüzünden mobil bir PR'ın web sahibini zorunlu onaylayıcı olarak çağırmasını önlemek için `packages/app/lib/` platform bazında ayrılır:

- `lib/mobil/` — yalnız mobil (Android) kodu → @yusufekenel
- `lib/web/` — yalnız web kodu → @muberrayener
- `lib/ortak/` — iki platformun paylaştığı kod (modeller, ortak widget'lar) → @yusufekenel @muberrayener

`CODEOWNERS`'ta özel satırlar genel `/packages/app/lib/` satırından **sonra** yazılır; GitHub son eşleşen satırı kullandığı için mobil dosya yalnız Yusuf'u, web dosya yalnız Müberra'yı gerektirir. Genel satır geçiş döneminde henüz taşınmamış dosyaları kapsar.

**Yedek sahip (2026-10-15).** `require_code_owner_reviews` yazarın kendi PR'ını onaylamasını kabul etmez. Tek sahipli bir alanda (ör. `packages/server/` → Çağdaş, `packages/infrastructure/` → Ertuğrul) yazar kendi PR'ı için onay bulamaz ve PR bypass'a kalır. Bunu bitirmek için her alana **@HuseyinEmreTech ikinci (yedek) sahip** olarak eklendi: tek sahipli yolda yazar yerine lead onay verir, PR normal akışla ilerler. Paylaşımlı yollarda (domain, application, contracts, `.github/`, `sonar-project.properties`) zaten tek sahip Hüseyin Emre'dir.

## 4. Domain'in hataya kapalı biçimi

Örnek, üstlenme kuralı (Rule 00, 02, 05):

```dart
// packages/domain/lib/src/report/report.dart (kuralın belgesi ve testi; üretimde aynı kural SQL'de uygulanır, ADR-08)
final class Report {
  Report._({required this.id, required this.reporterId, required this.status, this.assigneeId});

  final ReportId id;
  final UserId reporterId;
  final ReportStatus status;
  final UserId? assigneeId;

  /// Görevli bildirimi üstlenir. Geçersizse nesne değişmez, hata döner.
  ReportResult assign(Actor actor) {
    if (actor.role != Role.staff) return const ReportResult.failure(DomainError.onlyStaff);
    if (status != ReportStatus.yeni) return const ReportResult.failure(DomainError.invalidTransition);
    return ReportResult.success(_copy(status: ReportStatus.ustlenildi, assigneeId: actor.userId));
  }
}
```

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
| Kabul testleri (önceden yazılmış) | İlgili paketin `test/kabul/` klasörü | `bekliyor` (görev bitince kaldırılır) | Etiketsizler her PR |
| Entegrasyon testleri (gerçek PostgreSQL) | `packages/infrastructure/test/` | `db` | PostgreSQL servis konteyneriyle (hafta 4'te eklenir) |
| Sunucu testleri (HTTP) | `packages/server/test/` | - | Her PR |
| Widget testleri | `packages/app/test/` | - | Her PR |
| Mimari test | `test/architecture_test.dart` | - | Her PR |

Adlandırma: `metot_senaryo_beklenenSonuc` biçiminde açıklama, gövde Arrange / Act / Assert. Kapsam hedefi: `domain` ve `application` için %90, genel %70 (hafta 12'de ölçülür).

## 7. Bilinçli olarak eklenmeyenler

| Eklenmeyen | Neden |
| --- | --- |
| Durum yönetimi paketi (Riverpod, Bloc) | Ekranlar az ve basit; Flutter'ın kendi `ChangeNotifier` ve `ListenableBuilder`'ı yeter, öğrenme yükü azalır |
| Kod üretimi (`json_serializable`, `freezed`) | `fromJson`/`toJson` elle yazılır; üretilen kod yeni üyelerin anlatamayacağı satırlar demektir |
| ORM | Parametreli SQL okunur ve hocaya anlatılır; Rule 02 koşullu güncellemesi açıkça görünür |
| Bağımlılık enjeksiyonu paketi | Bağlama tek dosyada (`bin/main.dart`) elle yapılır |

## 8. Doğrulanmayanlar

Hafta 3-4'te küçük denemeyle doğrulanıp sonuç [teknoloji değişiklikleri](kayitlar/teknoloji-degisiklikleri.md) dosyasına yazılır:

- Flutter paketinin pub workspace içinde sorunsuz çalıştığı (Flutter 3.27 ve sonrası destekliyor, bizde denenmedi).
- `postgres`, `shelf`, `shelf_router`, parola hash ve EXIF temizleme için seçilecek paketlerin güncelliği ve bakım durumu (pub.dev'de kontrol edilecek).
- Konum ve kamera için seçilecek Flutter paketlerinin Android 36 SDK ile uyumu.
