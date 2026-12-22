---
title: Güvenlik ve Gizlilik
durum: Taslak
son-guncelleme: 2026-12-22
---

# Güvenlik ve Gizlilik

← [İndeks](00-index.md)

## Kapsam

Uygulama kampüs sorunlarını (arıza, temizlik, güvenlik) bildirmek içindir; kişileri bildirme aracı değildir. Kategoriler bunu yansıtır: `Ariza`, `Temizlik`, `Guvenlik`, `Diger`.

## Riskler ve kararlar

| Risk | Karar |
| --- | --- |
| Fotoğrafta kişi görünebilir | Karar: bildirim ekranında "fotoğrafta kişi olmamasına dikkat edin" uyarısı. **Mobilde uygulandı** (`report_create_screen.dart:189`: "Fotoğrafta kişi olmasın."); **web istemcisinde uygulanmadı** (`web/` HTML/JS dosyalarında böyle bir metin yok) |
| Fotoğraf dosyasında konum (EXIF) olabilir | Yüklemede EXIF temizlenir; konum yalnızca formdan alınır |
| Konum kişisel veridir | Yalnızca bildirim anında alınır: mobilde tek seferlik `Geolocator.getCurrentPosition` ya da bina seçimi; sürekli takip yok. Kampüs sınırı denetimi (Rule 06) uygulandı (#292): sunucu `CAMPUS_*` değerlerini açılışta yükler (`server.dart`, `campus_bounds_config.dart`); eksik ya da hatalıysa açılmaz. Sınır dışındaki GPS koordinatı `422 OUTSIDE_CAMPUS` ile reddedilir |
| Yetkisiz erişim | Rol tabanlı yetki; öğrenci yalnızca kendi bildirimlerini, görevli tüm bildirimleri görür; her endpoint'te sunucu tarafında kontrol |
| Fotoğraf adresini bilen herkes görebilir | Fotoğraf `GET /files/{reportId}/{ad}` ile giriş yapmış ve yetkili kullanıcıya sunulur: öğrenci yalnızca kendi bildiriminin, görevli her bildirimin fotoğrafını görür (Rule 01). Yetkisiz, olmayan ve bildirime ait olmayan adres aynı `404`'ü alır; dosyanın varlığı sızmaz. Adres sunucunun saklanan adresiyle birebir eşleşmeli, yol aşma (`..`) eşleşemez |
| Sahte veya spam bildirim | İstek hız sınırı (aşağıda); açıklama (5-500 karakter) ve fotoğraf zorunlu |
| Zararlı dosya yükleme | Yalnızca jpeg ve png, en fazla 5 MB; dosya adını sunucu üretir; çalıştırılabilir dosya kabul edilmez |
| Gizli bilgi sızması | `.env` ve `.env.*` ignore, `.env.example` takip edilir; şifre ve anahtar koda girmez |
| Parola saklama | Düz metin değil; bcrypt, iş yükü 12 (`PasswordHasher.defaultCost`). Kullanıcı yoksa da sahte bir özetle karşılaştırılır; yanıt süresinden hesabın varlığı anlaşılmaz |
| Aktarım | Canlıda HTTPS: `compose.prod.yaml` `https` profilindeki Caddy, Let's Encrypt sertifikası alır (`Caddyfile`). Canlı adres `https://194-62-52-90.sslip.io` ([ADR-06](adr/06-demo-ve-canli-ortam.md)); 12 Aralık 2026'da `GET /health` HTTPS üzerinden `200` döndü. Yerel ağ demosu HTTPS'sizdir |
| SQL Injection | Yalnızca parametreli sorgu |
| Yapay zeka üretimi kod | Çıktı okunur, statik analizle taranır; anlaşılmayan kod projeye alınmaz |
| Saklama süresi | Çözülen bildirimlerin fotoğrafı belirli süre sonra silinir (süre belirlenecek). **Henüz uygulanmadı:** kodda silme işi yok |

## Uygulanan güvenlik sınırları

Sunucunun ara katman sırası `packages/server/bin/server.dart` içindedir: istek günlüğü → güvenlik başlıkları → CORS → gövde sınırı → genel istek sınırı → giriş sınırı; korumalı uçlarda ayrıca JWT doğrulama ve denetim kaydı.

- Erişim ve yenileme JWT'lerinde sayısal `exp` zorunludur; imza, yayıncı (`campus-report`) ve süre denetimine ek olarak eksik bitiş zamanı reddedilir. Erişim belirteci 15 dakika, yenileme belirteci 7 gün geçerlidir. `JWT_ACCESS_SECRET` ve `JWT_REFRESH_SECRET` en az 32 karakter ve birbirinden farklı olmalıdır; değilse sunucu açılmaz (`jwt_config.dart`).
- Korumalı uçlar `Authorization: Bearer` ister; yoksa ya da geçersizse `401 UNAUTHORIZED`. Rol yetkisi sunucudadır: rol isteyen uçlarda `requireRole` yanlış role `403 FORBIDDEN` döner; bildirimin kime görüneceği (Rule 01) use case'tedir. Korumalı uçlardaki her değiştiren istek (POST, PUT, PATCH, DELETE) kullanıcı kimliği, yol ve durum koduyla denetim kaydına yazılır (`audit_log_middleware.dart`); giriş, yenileme ve çıkış (`/api/auth/*`) korumalı zincirin dışında olduğu için yazılmaz.
- HTTP yanıtları `X-Powered-By` içermez. Her yanıta `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'`, `Referrer-Policy: no-referrer`, `Strict-Transport-Security: max-age=31536000` ve `Cache-Control: no-store` eklenir. Dart HTTP sunucusunun eski filtreyi yeniden eklememesi için `X-XSS-Protection: 0` açıkça yazılır; OPTIONS yanıtları da güvenlik başlıklarından geçer (`security_headers_middleware.dart`). Caddy ayrıca `Server`, `Via` ve `X-Powered-By` başlıklarını siler. Web sayfalarının (`/`, `/reports.html`, `/detail.html`) başlıkları Dart sunucusundan değil Caddy'den gelir (#363): `Content-Security-Policy: default-src 'self'; img-src 'self' blob:; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'` ve `X-Frame-Options: DENY`. Bütün yanıtlara `Referrer-Policy: strict-origin-when-cross-origin` yalnız yanıtta yoksa eklenir; API yanıtları sunucunun `no-referrer` değerini korur.
- İstek gövdesi en fazla 6 MB'dır (5 MB fotoğraf ve form alanları): `Content-Length` büyükse gövde okunmadan, başlık yoksa okurken sınır aşıldığı anda `413 PAYLOAD_TOO_LARGE` döner (`body_limit_middleware.dart`). Caddy'de de `request_body max_size 6MB` vardır.
- Genel istek sınırı IP başına dakikada 100 istektir; aşılınca `429 RATE_LIMITED` ve `Retry-After` döner. Sayaçlar bellekte tutulur, sunucu yeniden başlayınca sıfırlanır. Sunucu `X-Forwarded-For` başlığına yalnızca `TRUSTED_PROXIES` içindeki adresten (canlıda Caddy, `172.29.77.2`) gelen istekte güvenir; aksi hâlde istemci sahte IP yazıp sınırı atlatabilirdi.
- Fotoğraf `GET /files/{reportId}/{ad}` ile sunulur (`file_endpoints.dart`); dosya adı 32 onaltılık karakter ve `.jpg`/`.png` uzantısıdır, sunucu üretir (`local_file_storage.dart`).
- Fotoğrafın dosya imzası JPEG veya PNG olmalı ve bildirilen tür tam olarak `image/jpeg` veya `image/png` ile eşleşmelidir. `image/jpg`, `application/octet-stream`, farklı büyük/küçük harf ve imza/tür uyuşmazlığı reddedilir. İstemcinin beyanı tek başına yeterli değildir. EXIF yeniden kodlamayla temizlenir.
- Dosya sınırı 5 × 1024 × 1024 bayt, piksel sınırı 25 milyon pikseldir. Bayt sınırında 5 MB mesajı; piksel sınırında ayrı bir piksel mesajı döner (`400 VALIDATION_ERROR`). Bozuk resim geçersiz biçim olarak reddedilir.
- `POST /api/auth/logout` gövdesindeki `refreshToken` SHA-256 özetiyle ilgili oturum iptal edilir. Belirteç düz metin saklanmaz. Çıkış tekrarlandığında veya bilinmeyen belirteç gönderildiğinde `204`; eksik/geçersiz gövdede `400` döner. İptal edilen belirteç yenilemede `401` alır. Mevcut yeniden kullanım koruması gereği iptal edilmiş belirteçle yenileme denemesi kullanıcının diğer açık yenileme oturumlarını da kapatır.
- Çıkış erişim JWT'sini anında iptal etmez; mevcut erişim belirteci kalan ömrü boyunca (en fazla 15 dakika) geçerlidir. Mobil ve web istemcileri önce yerel oturumu silip çıkış ucunu çağırır. Ağ erişimi yoksa yerel çıkış tamamlanır; uzaktan iptal doğrulanmış sayılmaz.
- `CORS_ORIGINS` virgülle ayrılan tam kaynak adresleridir; örnek: `http://localhost:8000,https://demo.example`. Yol, sonda `/`, sorgu, kullanıcı bilgisi ve `*` kabul edilmez; hatalı ayar sunucuyu başlatmaz. Boş/eksik ayarda hiçbir kaynak `Access-Control-Allow-Origin` almaz. İzinli kaynağa kendi adresi yazılır; `Vary: Origin` her yanıta eklenir. CORS kimlik doğrulama yerine geçmez; tarayıcı dışı istemciyi engellemez. Üretim compose dosyası bu ayarı sunucuya aktarır.
- Python rapor servisi HTTP hatalarında `{error: {code, message, details}}` biçimini kullanır. Geçersiz filtre `400 VALIDATION_ERROR` döner; doğrulama ayrıntısında yalnızca alan yolları bulunur. Ham istek, belirteç ve iç istisna ayrıntısı kullanıcıya döndürülmez.
- Canlı veritabanı (`compose.prod.yaml`) dışarıya port açmaz; yalnızca `internal: true` olan `database` ağındadır. Bu ağda yalnızca sunucu ve isteğe bağlı C# istatistik servisi vardır. Sunucu yönetici hesabıyla değil, ilk kurulumda `db/prod/ilk-kurulum.sh` ile açılan kısıtlı hesapla (`APP_DB_USER`, varsayılan `campus_app`) bağlanır: yalnızca `SELECT, INSERT, UPDATE, DELETE`; tablo açamaz, silemez, değiştiremez. C# servisi aynı hesabı `default_transaction_read_only=on` ile açar; yazma sorgusu veritabanında reddedilir. Sunucunun `8080` portu varsayılan olarak yalnızca `127.0.0.1`'e açılır. CI'da `scripts/compose-prod-test.sh` şunları denetler: veritabanı portu kapalı, `8080` yalnız `127.0.0.1`'de, Caddy'nin sabit adresi `TRUSTED_PROXIES` ile aynı ve otomatik aralığın dışında. İç ağ ve kısıtlı hesap bu betikte denetlenmez.
- SQL sorguları parametrelidir; ilk kurulum betiğinde de kullanıcı adı ve parola psql değişkeniyle verilir, SQL metnine eklenmez.

Uç sözleşmesi: [API tasarımı](05-api-design.md). Kaynak yapılandırması: [ortam örneği](../.env.example).

## Kişisel veri

Fotoğraf, konum, ad ve e-posta kişisel veri olabilir. Toplanan: ad, e-posta ve rol (hesap), bildirim açıklaması, fotoğraf ve konum (GPS noktası ya da bina). Öğrenci yalnızca kendi bildirimini, görevli tüm bildirimleri görür. Saklama süresi henüz belirlenmedi (yukarıda). Bu bir ders projesidir; hukuki görüş yerine geçmez.

## Demo verisi

Sunumda ve testte yalnızca sahte kullanıcı ve sahte fotoğraf kullanılır; gerçek öğrenci verisi konmaz. Örnek veri `db/seed/` altında sahte değerlerle tutulur (`001_ornek.sql`, `002_demo.sql`, `demo-fotolar/`). Demo verisi canlıya yüklenmez; canlıda hesaplar `db/hesap/hesap-ekle.sql` ile açılır ([ADR-06](adr/06-demo-ve-canli-ortam.md)).

## Güvenlik testleri

| Konu | Nerede |
| --- | --- |
| Yanlış rol, başkasının bildirimi, girişsiz istek, yanlış parola | `test/e2e/test_bildirim_akisi.py`; `packages/server/test/endpoint/`, `packages/application/test/` |
| Geçersiz dosya türü ve boyutu, piksel sınırı, EXIF temizleme | `packages/infrastructure/test/storage/local_file_storage_test.dart`; 5 MB üstü fotoğraf E2E'de |
| İstek sınırı, gövde sınırı, CORS, güvenlik başlıkları, JWT | `packages/server/test/middleware/`, `packages/server/test/service/token_service_test.dart`, `packages/server/test/security_hardening_test.dart` |
| Gerçek HTTP'de başlıklar, CORS ve kalıcı çıkış | `test/security/check_http.py` (CI'daki `PostgreSQL ve HTTP güvenlik` işi) |
| Canlı compose ayarları (port, `TRUSTED_PROXIES`) | `scripts/compose-prod-test.sh` |

Testlerin nasıl çalıştırıldığı: [geliştirme süreci](08-development-process.md#test).

## Giriş denemesi sınırı

Giriş sınırının süreç testleri `PORT=0` ile kendi sunucusunu açar; işletim sisteminin seçtiği port başlangıç günlüğünden okunur. Böylece 8080 başka bir süreçte açıkken de istekler testin kendi sunucusuna gider. `PORT` tanımsızsa 8080 kullanılır; 0-65535 dışındaki veya tam sayı olmayan değer sunucuyu çıkış kodu 1 ile durdurur. Bu ayar doğrudan `dart run` içindir; canlı compose'un port eşlemesi değişmez.

PORT sınırları saf yapılandırma fonksiyonunda sınanır; geçersiz ayarla gerçek sunucunun dinlemeye başlamadan çıkması da ayrı bir süreç testiyle doğrulanır. Hazır olma okuyucusu JSON olmayan ve hazır olmayı bildirmeyen günlük satırlarını atlar. Süreç testleri soğuk derleme için en fazla 45 saniye hazır olma süresi ve test başına 2 dakika üst sınır kullanır; sunucu erken kapanırsa beklemek yerine test hemen başarısız olur.

Sunucu `LOGIN_RATE_LIMIT_PER_MINUTE` değerini başlangıçta okur. Tanımsızsa IP başına dakikada 5 giriş isteği kabul edilir. Başarılı ve başarısız girişler sayılır. Sıfır, negatif, boş veya tam sayı olmayan değerde sunucu açılmaz. Değer `compose.prod.yaml`'da `${LOGIN_RATE_LIMIT_PER_MINUTE:-5}` ile sunucuya aktarılır; demo gününde `.env`'de artırılabilir (varsayılan 5). `.env.example` ve `scripts/compose-prod-test.sh` bu aktarımı doğrular.
