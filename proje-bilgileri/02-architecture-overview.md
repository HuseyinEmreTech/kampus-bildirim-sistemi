---
title: Mimari Genel Bakış
durum: Güncel
son-guncelleme: 2026-12-22
---

# Mimari Genel Bakış

← [İndeks](00-index.md)

> Aşağıdaki teknolojiler kodda kullanılıyor. Gerekçe: [ADR-01](adr/01-dart-backend-postgresql.md) (çekirdek), [ADR-04](adr/04-cok-dilli-web-ve-servisler.md) (web ve yan servisler).

## Teknoloji tablosu

| Konu | Teknoloji | Açıklama |
| --- | --- | --- |
| Mobil istemci | Flutter (Dart), `packages/app` | Android; `lib/mobil/` altında 7 ekran |
| Web istemcisi | HTML, CSS, JS (ES modülleri), `web/` | Görevli: liste, üstlenme, sonuç fotoğrafıyla çözme; derleme adımı yok; yerel geliştirmede statik sunucuyla, canlıda Caddy ile API'yle aynı adresten açılır |
| Backend | Dart, Shelf | Küçük ve anlaşılır çatı; akışı okunabilir tutar |
| Veritabanı | PostgreSQL 16 | Durum değişimi ve bildirimin aynı işlemde yazılması (ACID) için |
| Veritabanı erişimi | `postgres` paketi | Parametreli sorgu (SQL Injection'a karşı) |
| Şema yönetimi | Elle SQL dosyaları (`db/migrations/`) | Ek araç gerektirmez |
| Fotoğraf depolama | Sunucu diski (`FILES_DIR`), veritabanında adres | `LocalFileStorage`; canlıda `compose.prod.yaml`'daki `files` diski |
| Test | Dart `test` paketi, elle yazılmış sahte depolar | Paket testleri; mock kütüphanesi yok |
| Entegrasyon testi | Gerçek PostgreSQL 16 (CI'da `postgres:16-alpine` servisi) | `dart test -t db` ve `test/e2e/` altındaki HTTP kabul testleri (pytest) |
| Yan servis testleri | `pytest` (Python), `dotnet test` (C#), başsız tarayıcı (web) | CI'da ayrı işler (`.github/workflows/ci.yml`) |
| Konteyner | Podman + podman-compose **veya** Docker + Docker Compose | Aynı compose dosyaları (`compose.yaml`, `compose.prod.yaml`) ikisinde de çalışır; herkes kendi ortamını seçer |
| Kod kalitesi | `dart format`, `dart analyze --fatal-infos`, mimari test; kapsam `scripts/kapsam.sh`; SonarQube Cloud | Sonar her PR'da ve `main`'e her push'ta tarıyor (`.github/workflows/sonar.yml`, [ADR-02](adr/02-kalite-araci-sonarqube-cloud.md)) |
| Dağıtım | VPS üzerinde `compose.prod.yaml`, HTTPS için Caddy | Deneme ve demo için ([ADR-06](adr/06-demo-ve-canli-ortam.md)) |

Paket sürüm kısıtları her paketin `pubspec.yaml` dosyasında, kilitli sürümler kökteki `pubspec.lock`'tadır.

## Bileşenler

İstemciler ve yan servisler Dart çekirdeğinin etrafında durur; oklar isteği başlatandan karşılayana doğrudur. Bütün yazma işleri ve kimlik doğrulama çekirdekte kalır; iki yan servis yalnızca okur ([ADR-04](adr/04-cok-dilli-web-ve-servisler.md)). Aynı diyagram [README §5](../README.md#5-mimari)'te.

```mermaid
flowchart LR
    subgraph istemci["İstemciler"]
        mobil["Mobil<br/>Flutter · packages/app"]
        web["Web<br/>HTML/CSS/JS · web/"]
    end
    subgraph cekirdek["Dart çekirdeği (Shelf, :8080)"]
        server["server<br/>HTTP uçları, kimlik, hata eşleme"]
        application["application<br/>kullanım senaryoları"]
        domain["domain<br/>varlıklar ve kurallar"]
        infrastructure["infrastructure<br/>PostgreSQL ve dosya"]
        contracts["contracts<br/>istemcinin okuduğu yanıtlar"]
    end
    python["Python rapor servisi<br/>FastAPI · :8001"]
    csharp["C# istatistik servisi<br/>.NET"]
    db[("PostgreSQL 16")]
    files[("Fotoğraf klasörü<br/>FILES_DIR")]

    mobil -- "REST/JSON + JWT" --> server
    web -- "REST/JSON + JWT" --> server
    python -- "REST/JSON, görevli belirteci" --> server
    mobil --> contracts
    server --> contracts
    server --> application
    server --> infrastructure
    application --> domain
    infrastructure --> application
    infrastructure --> domain
    infrastructure -- "parametreli SQL" --> db
    infrastructure --> files
    csharp -- "salt okunur SQL" --> db
```

- **Mobil ve web** yalnızca çekirdeğin REST API'siyle konuşur. `contracts` paketindeki yanıt DTO'ları (`dto.dart`) uygulama (`packages/app/lib/mobil/features/reports/data/report_json.dart`) ve sunucu (`packages/server/lib/src/mapper/report_mapper.dart`) tarafından #305 ile kullanılıyor (21 Aralık 2026, PR #388; [ADR-09](adr/09-campus-contracts-teslim-sonrasi.md)).
- **Python rapor servisi** (`services/python-report-service`) `GET /api/reports/export` ucunda, gelen isteğin `Authorization` başlığıyla çekirdeğin `GET /api/reports` ucunu çağırır ve CSV üretir; veritabanına bağlanmaz. Canlıda Caddy `/api/reports/export*` isteklerini bu servise yönlendirir.
- **C# istatistik servisi** (`services/rapor-istatistik`, .NET 10) `GET /api/stats/summary` ve `GET /api/stats/export.csv` uçlarını yalnız `Staff` rolüne açar; veritabanını `default_transaction_read_only=on` bağlantısıyla okur, çekirdeğin erişim belirtecini aynı `JWT_ACCESS_SECRET` ile doğrular. Canlıda Caddy `/api/stats/*` isteklerini bu servise yönlendirir; port ayrıca yalnız `127.0.0.1`'e açılır.
- İki yan servis de `compose.prod.yaml`'da `servisler` profilindedir; çekirdek onlara bağlı değildir, kapalıyken etkilenmez.

## Katmanlar

Dart çekirdeği dört katmandır: `domain`, `application`, `infrastructure`, `server`. Paket kuralları `test/architecture_test.dart` ile CI'da denetlenir.

```mermaid
flowchart LR
    server --> application
    server --> infrastructure
    server --> domain
    infrastructure --> application
    application --> domain
    infrastructure --> domain
```

- **Domain:** varlıklar, değer nesneleri, iş kuralları. Hiçbir katmana bağlı değildir.
- **Application:** kullanım senaryoları (servisler) ve depo arayüzleri (ör. `ReportRepository`). Fotoğraf saklama `infrastructure` içindeki `LocalFileStorage` ile yapılır; sunucu onu doğrudan kullanır.
- **Infrastructure:** PostgreSQL ve dosya sistemi gerçeklemeleri.
- **Server:** HTTP endpoint'leri, kimlik doğrulama, hata eşleme; iş kuralı yazmaz. İstisnalar: giriş ve belirteç işleri (`AuthService`, `TokenService`, `PasswordHasher`) `packages/server/lib/src/service/` altındadır; bina, kullanıcı ve bildirim uçları application katmanı olmadan doğrudan infrastructure depolarını kullanır; seçilen binanın var olduğu (Rule 06) `ReportCreationEndpoint`'te denetlenir.
- **Bağlama:** bağımlılıklar `packages/server/bin/server.dart` içinde verilir; somut sınıfı yalnızca orası bilir.

Zengin domain nesnesi: özel yapıcı (`Report._`), `final` alanlar, setter yok; doğrulama `create` fabrika metodunda, geçersiz nesne oluşamaz. Veritabanındaki kayıt `Report.restore` ile, kural denetlemeden geri kurulur.

**Durum geçişi nerede uygulanır:** `Report.assign` / `Report.resolve` kuralı belgeler ve testlerde çalışır; üstlenme ve çözme yarışına karşı koruma veritabanındaki koşullu `UPDATE`'tedir ve use case'ler depoyu çağırır. Gerekçe: [ADR-08](adr/08-durum-gecisi-sql-atomik.md).

## Dil, kapsam ve bilinçli sadeleştirmeler

- **Ölçek:** ders projesi, tek kampüs, birkaç yüz kullanıcı, canlı demo. Bu ölçekte mikroservis, kuyruk ve önbellek **gereksiz karmaşıklık borcudur** (hocanın ders notları, Gün 06). Mimari sınır: **tek dağıtılabilir backend, katmanlı mimari, tek veritabanı** ([kapsam](01-project-scope.md)).
- **Dil:** ders "dil ve framework bağlayıcı değil, hâkim olduğunla git" diyor. Başta ürün tek dilli (Dart/Flutter) planlanmıştı ([ADR-03](adr/03-katmanli-mimari-ve-tek-dil.md)); [ADR-04](adr/04-cok-dilli-web-ve-servisler.md) ile karar değişti: **çekirdek Dart'ta sabit, kenarlar çok dilli**. Web istemcisi HTML/CSS/JS, rapor dışa aktarma Python, istatistik C# ile yazıldı. Yan servisler yalnızca okur; transaction gerektiren işler ve kimlik doğrulama çekirdekte kalır. Böylece herkes güçlü olduğu dilde katkı verirken sistem dağıtık karmaşıklığa sürüklenmez.
- Gerekçe ve karar: [ADR-03](adr/03-katmanli-mimari-ve-tek-dil.md) (yerini [ADR-04](adr/04-cok-dilli-web-ve-servisler.md) aldı).

## Uyulacak ilkeler

- SOLID ilkeleri, Clean Code prensipleri
- Bir metot bir görev; iç içe koşul yerine erken çıkış
- Sabitler ve limitler adlandırılmış sabittir ya da yapılandırmadan gelir (kampüs sınırı `.env`'deki `CAMPUS_*` değerleri; sunucu açılışta okur, kampüs dışı konum `422 OUTSIDE_CAMPUS` ile reddedilir, #292)
- Beş ve üzeri parametre yerine istek nesnesi
- Sırlar yalnızca ortam değişkenlerinde ([güvenlik](06-security-and-privacy.md))

## API standartları

- RESTful; kaynaklar çoğul isimle (`/api/reports`)
- Listeleme endpoint'leri sayfalama destekler (`page`, `pageSize`)
- Oluşturma `POST`, güncelleme `PUT`
- Hata gövdesi tek biçimde: `{ "error": { "code", "message", "details" } }`
- JSON alanları `camelCase`

Ayrıntı: [API tasarımı](05-api-design.md).

## Dağıtım

Canlı ortamda `compose.prod.yaml` ile sunucu ve PostgreSQL. Veritabanı yalnız iç ağdadır (`database`, `internal: true`), port açılmaz; sunucu yönetici hesabıyla değil, `db/prod/ilk-kurulum.sh`'in açtığı kısıtlı `APP_DB_USER` hesabıyla bağlanır. Fotoğraflar `files` diskinde kalır. HTTPS `https` profilindeki Caddy ile (`Caddyfile`): `/api/reports/export*` Python servisine, `/api/stats/*` C# istatistik servisine, `/api/*`, `/files/*` ve `/health` `server:8080`'e gider, geri kalan istekler web istemcisinin statik dosyalarından sunulur; istek gövdesi 6 MB ile sınırlıdır. Sunucu portu varsayılan olarak yalnız `127.0.0.1`'e açılır. Yan servisler `servisler` profilindedir. Web istemcisi (`web/`) canlıda Caddy'ye salt okunur bağlanır (`/srv/web`) ve API'yle aynı adresten sunulur; yerel geliştirmede ayrı bir statik sunucuyla açılır ([web/README](../web/README.md)). Yerel geliştirmede `compose.yaml` yalnızca PostgreSQL'i açar. Yapılandırma ve sırlar `.env` ile verilir, repo'ya girmez. İki dosya da Podman ve Docker ile çalışır. Çalıştırma adımları: [README §10](../README.md#10-kurulum-ve-çalıştırma).
