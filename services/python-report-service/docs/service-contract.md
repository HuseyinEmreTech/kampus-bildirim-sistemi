# Python rapor dışa aktarma servisi

Bu FastAPI servisi raporları kendi veritabanında tutmaz ve çekirdek API'ye yazma
isteği göndermez. Görevli erişim belirtecini çekirdek API'ye iletir; servis
`GET /api/reports` yanıtındaki sayfaları alıp CSV olarak döndürür. Yetki denetimi
çekirdek API'de yapılır. Bildirim ve durum geçmişi yazımı Dart çekirdeğinin
transaction'ında kalır.

## Sözleşme

### `GET /health`

Servis sağlık kontrolü:

```json
{"status": "ok"}
```

### `GET /api/reports/export`

`Authorization: Bearer <access-token>` başlığı zorunludur. Belirteç görevli
belirteci olmalıdır; rol ve erişim doğrulamasını çekirdek API yapar.

| Sorgu parametresi | Gerekli | Değer |
| --- | --- | --- |
| `status` | Hayır | `Yeni`, `Ustlenildi`, `Cozuldu` |
| `category` | Hayır | `Ariza`, `Temizlik`, `Guvenlik`, `Diger` |
| `assignee` | Hayır | Çekirdek API yalnızca `me` kabul eder (isteği yapan görevlinin üstlendikleri); başka değerde çekirdek `400` döner |
| `buildingId` | Hayır | Bina kimliği (UUID) filtresi; UUID değilse çekirdek `400` döner |

Servis `status`, `category`, `assignee` ve `buildingId` filtrelerini çekirdek
API'ye iletir ve yapılandırılmış sayfa boyutuyla
(çekirdek API'nin kabul ettiği üst sınır 100) tüm sayfaları alır. CSV UTF-8
biçimindedir; sütunlar `reportId`, `category`, `description`,
`status`, `createdAt`, `place` sırasındadır ve ilk satır başlıktır. Kullanıcı
girdilerindeki e-tablo formülleri etkisizleştirilir: baştaki boşluklar atıldıktan
sonra `=`, `+`, `-` ya da `@` ile başlayan değerin önüne `'` eklenir. Tüm sayfalar
alınıp CSV bellekte kurulduktan sonra yanıt döner.

`buildingId` filtresini çekirdek API uygular (#160).

Hata gövdesi çekirdekle aynı biçimdedir:
`{ "error": { "code", "message", "details" } }`. Geçersiz filtrede `details`
yalnızca alan adlarını içerir; belirteç ve gönderilen değer yanıta yazılmaz.

| Durum | Anlam |
| --- | --- |
| `200` | CSV dosyası (`REPORT_EXPORT_FILENAME` ile yapılandırılır) |
| `400` `VALIDATION_ERROR` | `status` ya da `category` değeri geçersiz (FastAPI'nin varsayılan `422`'si kullanılmaz) |
| `401` `UNAUTHORIZED` | `Authorization` başlığı `Bearer <belirteç>` biçiminde değil |
| Çekirdeğin `4xx` kodu | Çekirdek API isteği reddetti; durum kodu aynen döner (ör. belirteç geçersizse `401`, öğrenci belirtecinde `403`, geçersiz `assignee` ya da `buildingId` için `400`) |
| `500` `INTERNAL_ERROR` | Beklenmeyen hata |
| `502` `BAD_GATEWAY` | Çekirdek API erişilemiyor, `5xx` döndü veya sözleşmeye uymayan yanıt döndürdü |

## Yapılandırma

Servis çalışma ayarlarını yalnızca ortam değişkenlerinden alır; eksik veya
geçersiz değer varsa başlamaz. Servisin kendisi varsayılan değer kullanmaz;
`compose.prod.yaml` bu değişkenleri doldurur: port `8001` sabittir; zaman aşımı
`10`, sayfa boyutu `100` ve dosya adı `reports.csv`, `.env`'de başka değer
verilmezse kullanılır.

| Değişken | Açıklama |
| --- | --- |
| `CORE_API_BASE_URL` | Çekirdek API'nin mutlak HTTP(S) adresi |
| `CORE_API_TIMEOUT_SECONDS` | Çekirdek API isteği zaman aşımı |
| `CORE_API_PAGE_SIZE` | Çekirdek API'den istenecek sayfa boyutu (1-100) |
| `SERVICE_HOST` | Uvicorn'un dinleyeceği adres |
| `SERVICE_PORT` | Servis portu (1-65535) |
| `SERVICE_HEALTHCHECK_HOST` | Docker health check'in TCP bağlantısı kuracağı host |
| `SERVICE_HEALTHCHECK_TIMEOUT_SECONDS` | Health check TCP bağlantısı zaman aşımı |
| `REPORT_EXPORT_FILENAME` | CSV indirme dosya adı (yol değil) |

## Yerel çalıştırma

Python 3.12 ve `pip` gereklidir. Ayarları PowerShell oturumunda belirleyin:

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

Docker health check, `SERVICE_HEALTHCHECK_HOST` ve `SERVICE_PORT` ayarlarına
TCP bağlantısı kurarak servis portunun dinlediğini kontrol eder; HTTP isteği
göndermez. Ayrı `/health` endpoint'i uygulama seviyesinde kontrol için
kullanılabilir. `SERVICE_HOST` dinleme adresidir; Docker'da çoğunlukla
`0.0.0.0` olacağı için health check hedefinden ayrı yapılandırılır. CSV
indirmek için çekirdek API'den alınmış görevli access token'ını iletin:

```powershell
curl.exe -H "Authorization: Bearer <access-token>" `
  "http://localhost:8001/api/reports/export?status=Yeni"
```

Testleri çalıştırma:

```powershell
python -m pytest -q
```

## Docker

Servisi kendi klasörü build context olacak şekilde oluşturun. `docker run` için
yukarıdaki tüm ayarları `--env` ile sağlayın. Örnek:

```powershell
docker build -t campus-python-report-service .
docker run --rm -p 127.0.0.1:8001:8001 `
  -e CORE_API_BASE_URL=http://host.docker.internal:8080 `
  -e CORE_API_TIMEOUT_SECONDS=10 `
  -e CORE_API_PAGE_SIZE=100 `
  -e SERVICE_HOST=0.0.0.0 `
  -e SERVICE_PORT=8001 `
  -e SERVICE_HEALTHCHECK_HOST=127.0.0.1 `
  -e SERVICE_HEALTHCHECK_TIMEOUT_SECONDS=2 `
  -e REPORT_EXPORT_FILENAME=reports.csv `
  campus-python-report-service
```

Konteyner içindeki health check, yapılandırılmış host ve portta TCP bağlantısı
kurar. Docker ağı çekirdek API'ye erişemiyorsa `CORE_API_BASE_URL` değerini o
ağda erişilebilir çekirdek API adresine göre ayarlayın. Host port eşlemesinde
sağdaki port, `SERVICE_PORT` ile aynı olmalıdır. Örnek port eşlemesi yalnızca
host makineden erişilebilir.

Canlı Compose kurulumunda servis ve Caddy profillerini birlikte başlatın:

```powershell
docker compose -f compose.prod.yaml --profile https --profile servisler up -d --build
```

8001 portu hosta yayınlanmaz. HTTPS profilindeki Caddy (kökteki `Caddyfile`)
`/api/reports/export*` yolunu bu servise, `/api/stats/*` yolunu C# istatistik
servisine (`rapor-istatistik:8080`), `/api/*`, `/files/*` ve `/health`
isteklerini çekirdeğe (`server:8080`) iletir; geri kalan istekler statik web
dosyalarından (`/srv/web`) sunulur. Servis
çekirdeğe `CORE_API_BASE_URL=http://server:8080` ile ulaşır. PostgreSQL ayrı
bir iç ağdadır (`database`) ve Python servisi bu ağa bağlı değildir.
