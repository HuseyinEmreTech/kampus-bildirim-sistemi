# Rapor İstatistik Servisi (C#)

Issue #92, [ADR-04](../../proje-bilgileri/adr/04-cok-dilli-web-ve-servisler.md). Bildirimler hakkında **okuma ağırlıklı** istatistik veren küçük bir .NET 10 servisi. Çekirdek (Dart) çalışmaya devam eder; bu servis kapatılırsa ürün etkilenmez.

## Sınırlar

- Çekirdeğin PostgreSQL veritabanını **yalnızca okur**: bağlantı `default_transaction_read_only=on` ile açılır, yazma sorgusu reddedilir.
- Giriş Dart çekirdeğinde kalır. Bu servis, çekirdeğin ürettiği **erişim belirtecini** aynı sırla (`JWT_ACCESS_SECRET`, HS256, `iss=campus-report`) doğrular; yeni giriş adresi yoktur.
- Kişisel veri dönmez: yalnızca sayılar.

## Uçlar

| Uç | Rol | Yanıt |
| --- | --- | --- |
| `GET /health` | Herkes | `200 { "status": "ok" }` |
| `GET /api/stats/summary` | Görevli (`Staff`) | `200 { "total", "byStatus": { "Yeni", "Ustlenildi", "Cozuldu" }, "byCategory": { "Ariza", "Temizlik", "Guvenlik", "Diger" }, "averageResolutionHours" }` |
| `GET /api/stats/export.csv` | Görevli (`Staff`) | `200 text/csv`, dosya adı `bildirimler.csv`: `reportId,category,status,place,buildingId,createdAt,takenAt,resolvedAt` (UTC, ISO 8601). Açıklama ve kişi kimlikleri yok |

- Her durum ve kategori, bildirim olmasa da `0` ile döner.
- `averageResolutionHours`: çözülen bildirimlerin oluşturulmadan çözülmeye ortalama süresi (saat, 1 ondalık); çözülen yoksa `null`.
- CSV: RFC 4180 (virgül, CRLF), UTF-8 BOM'lu (Excel Türkçe karakterleri doğru göstersin). `=`, `+`, `-`, `@`, sekme ya da satır başı (CR) ile başlayan metnin önüne `'` eklenir; dosyayı açan görevlinin Excel'inde formül çalışmasın (CSV injection). Satırlar veritabanından geldikçe yazılır, bellekte toplanmaz.
- Hata biçimi çekirdekle aynı: belirteç yok, geçersiz, süresi dolmuş ya da başka sırla imzalı `401 UNAUTHORIZED`, öğrenci `403 FORBIDDEN`; gövde `{ "error": { "code", "message", "details" } }`.

## Çalıştırma

Gerekenler: .NET SDK 10 ve çalışan çekirdek veritabanı (repo kökünde `docker compose up -d`; geliştirme veritabanı `localhost:5440`'ta açılır, `.env`'de `POSTGRES_PORT` ile değişir).

```powershell
cd services/rapor-istatistik
$env:DATABASE_URL = "postgres://<kullanici>:<parola>@localhost:5440/campus?sslmode=disable"
$env:JWT_ACCESS_SECRET = "<.env'deki JWT_ACCESS_SECRET>"
dotnet run --project src/RaporIstatistik
```

`dotnet run` adresi `Properties/launchSettings.json`'dan alır: `http://localhost:5259`.

Testler (veritabanı gerekmez; CI'daki `C# rapor-istatistik` işi de aynı komutu çalıştırır):

```powershell
dotnet test RaporIstatistik.slnx
```

Docker:

```powershell
docker build -t rapor-istatistik services/rapor-istatistik
docker run --rm -p 8090:8080 -e DATABASE_URL=... -e JWT_ACCESS_SECRET=... rapor-istatistik
```

## Canlı ortamda (compose)

Servis `compose.prod.yaml`'da `servisler` profiliyle gelir (#168). Profil verilmezse açılmaz; sunucu bu servise bağlı değildir, servis kapalıyken çekirdek çalışmaya devam eder. Değişkenler kökteki `.env` dosyasından okunur (`APP_DB_PASSWORD`, `JWT_ACCESS_SECRET`); servis sunucuyla aynı kısıtlı veritabanı hesabını kullanır ve bağlantıyı salt okunur açar.

Repo kökünden:

```powershell
docker compose -f compose.prod.yaml --profile servisler up -d --build
```

Port yalnızca bu bilgisayara açılır: `http://127.0.0.1:8090` (değiştirmek için `.env`'de `ISTATISTIK_PORT`). `main`'deki `Caddyfile`'da `/api/stats` yönlendirmesi henüz yoktur; HTTPS profili açıkken de bu servise dışarıdan ulaşılmaz. Yönlendirmeyi açık PR #324 ekliyor; birleşince `/api/stats/*` Caddy üzerinden bu servise gider. Servis veritabanına `database` iç ağından ulaşır (`db` yalnız o ağda). İmajın `HEALTHCHECK`'i aynı ikiliyi `--healthcheck` ile çalıştırıp `/health`'i sorar; durum `docker ps`'te `(healthy)` olarak görünür. Ayarları denetleyen test: `bash scripts/compose-servisler-test.sh`.

### Elle doğrulama (200 ve 403)

Yalnızca kendi bilgisayarında, demo hesaplarıyla. Demo verisini canlı sunucuya yükleme (kök README, "Demo verisi").

```powershell
cmd /c "docker exec -i campus-canli-db-1 psql -q -v ON_ERROR_STOP=1 -U campus -d campus < db\seed\001_ornek.sql"
cmd /c "docker exec -i campus-canli-db-1 psql -q -v ON_ERROR_STOP=1 -U campus -d campus < db\seed\002_demo.sql"

$g = (Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/api/auth/login -ContentType "application/json" -Body '{"email":"hakan@ornek.edu","password":"Demo.1234"}').accessToken
$o = (Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/api/auth/login -ContentType "application/json" -Body '{"email":"elif@ornek.edu","password":"Demo.1234"}').accessToken

"gorevli: " + (Invoke-WebRequest http://127.0.0.1:8090/api/stats/summary -Headers @{Authorization="Bearer $g"} -UseBasicParsing).StatusCode
try { Invoke-WebRequest http://127.0.0.1:8090/api/stats/summary -Headers @{Authorization="Bearer $o"} -UseBasicParsing | Out-Null; "ogrenci: 200 (beklenmedik)" } catch { "ogrenci: " + [int]$_.Exception.Response.StatusCode }
```

Beklenen: `gorevli: 200`, `ogrenci: 403`. Komutlar Windows PowerShell 5.1 ve PowerShell 7'de aynı çalışır. Konteyner adı `campus-canli-db-1` compose proje adından gelir (`name: campus-canli`).

Servis kapalıyken çekirdeğin etkilenmediğini görmek için:

```powershell
docker stop campus-canli-rapor-istatistik-1
(Invoke-WebRequest http://127.0.0.1:8080/health -UseBasicParsing).StatusCode   # 200
docker start campus-canli-rapor-istatistik-1
```

Kapatmak: `docker compose -f compose.prod.yaml --profile servisler down` (veri diskte kalır).

## Ortam değişkenleri

| Ad | Açıklama |
| --- | --- |
| `DATABASE_URL` | Çekirdekle aynı biçim; salt okunur kullanılır |
| `JWT_ACCESS_SECRET` | Çekirdekle aynı erişim belirteci sırrı, en az 32 karakter |

## Sonra

- CI işi #250 ile, `compose.prod.yaml`'a ekleme #168 ile yapıldı.
