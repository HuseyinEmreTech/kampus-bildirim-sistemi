---
title: API Tasarımı
durum: Güncel
son-guncelleme: 2026-12-22
---

# API Tasarımı

← [İndeks](00-index.md)

Standartlar: [Mimari genel bakış](02-architecture-overview.md). Modeller: [Domain tasarımı](03-domain-design.md).

Makinenin okuyabileceği tanım: `packages/server/openapi.yaml` (OpenAPI 3). Görüntülemek için içeriği [Swagger Editor](https://editor.swagger.io)'a yapıştırın. Yalnızca çalışan uçları içerir; uç eklenince aynı PR'da güncellenir.

## Endpoint'ler

| Endpoint | Metot | Rol | Açıklama |
| --- | --- | --- | --- |
| `/api/auth/login` | POST | Herkes | Giriş yapar; erişim ve yenileme belirteci döner |
| `/api/auth/refresh` | POST | Herkes | Yenileme belirteciyle yeni belirteç çifti alır; eski belirteç iptal olur |
| `/api/auth/logout` | POST | Yenileme belirtecine sahip istemci | Gönderilen yenileme oturumunu iptal eder; gövdesiz `204` |
| `/api/reports` | POST | Öğrenci | Yeni bildirim (fotoğraf, konum, kategori, açıklama) |
| `/api/reports` | GET | Görevli | Sayfalı liste; `status`, `category`, `assignee`, `page`, `pageSize` |
| `/api/me/reports` | GET | Öğrenci | Kendi bildirimleri, sayfalı |
| `/api/reports/{id}` | GET | İlgili öğrenci veya görevli | Detay ve durum geçmişi |
| `/api/reports/{id}/assignment` | PUT | Görevli | "İlgileniyorum" (üstlen) |
| `/api/reports/{id}/resolution` | PUT | Üstlenen görevli | Çözüldü işaretle |
| `/api/me/notifications` | GET | Öğrenci | "Çözüldü" bildirimleri; sayfalı, okunmamış sayısıyla |
| `/api/me/notifications/{id}/read` | PUT | Öğrenci | Okundu işaretle |
| `/api/users/me` | GET | Giriş yapmış herkes | Kendi profil bilgisi (`userId`, `fullName`, `email`, `role`); parola özeti yok |
| `/api/buildings` | GET | Giriş yapmış herkes | Bina listesi (konum izni yokken seçim için) |
| `/api/buildings/{id}` | GET | Giriş yapmış herkes | Tek binanın adı ve koordinatı |
| `/files/{id}/{name}` | GET | İlgili öğrenci veya görevli | Bildirimin fotoğrafı (`photoUrl`, `resolutionPhotoUrl`); yetkisizse `404` (aşağıda "Fotoğraf sunumu") |
| `/health` | GET | Herkes | Sağlık kontrolü |

**Aynı köken (#221).** Canlıda Caddy web istemcisini ve API'yi aynı adresten sunar, bu yüzden CORS gerekmez. `.env.example` kopyalandığında `CORS_ORIGINS` localhost değerleriyle gelir; canlıdaki `.env`'de bu satırı boşaltın. Yerel geliştirmede web ayrı portta (`localhost:8000`) açıldığı için sunucu yalnız bu listedeki adreslere CORS başlığı verir (`cors_preflight_returnsAllowHeaders`).

## Parametreler

| Parametre | Endpoint | Zorunlu | Açıklama |
| --- | --- | --- | --- |
| `status` | `GET /api/reports` | Hayır | `Yeni`, `Ustlenildi`, `Cozuldu` |
| `category` | `GET /api/reports` | Hayır | `Ariza`, `Temizlik`, `Guvenlik`, `Diger` |
| `assignee` | `GET /api/reports` | Hayır | `me` ise yalnızca isteği yapan görevlinin üstlendikleri |
| `buildingId` | `GET /api/reports` (ve `GET /api/me/reports`) | Hayır | Yalnızca bu binadaki bildirimler (bina kaynaklı konum). Kimlik UUID değilse `400 VALIDATION_ERROR` (`details: "buildingId"`). `total` aynı süzgeçle hesaplanır |
| `page` | Listeler | Hayır | 1'den başlar, varsayılan 1 |
| `pageSize` | Listeler | Hayır | Varsayılan 20, en fazla 100 |

## Hata biçimi ve durum kodları

```json
{ "error": { "code": "VALIDATION_ERROR", "message": "Açıklama en az 5 karakter olmalı.", "details": "description" } }
```

| Durum | Kod | Ne zaman |
| --- | --- | --- |
| 400 | `VALIDATION_ERROR` | Geçersiz istek |
| 401 | `UNAUTHORIZED` | Giriş yok, erişim ya da yenileme belirteci geçersiz/süresi dolmuş |
| 401 | `INVALID_CREDENTIALS` | E-posta veya parola hatalı (hangisi olduğu söylenmez) |
| 403 | `FORBIDDEN` | Rol yetkisi yok |
| 404 | `NOT_FOUND` | Kayıt yok |
| 409 | `CONFLICT` | Bildirim zaten üstlenilmiş |
| 409 | `INVALID_TRANSITION` | Bildirimin şu anki durumunda bu işlem yapılamaz |
| 413 | `PAYLOAD_TOO_LARGE` | İstek gövdesi 6 MB'ı geçiyor (5 MB fotoğraf + form alanları); `Content-Length` biliniyorsa ve 6 MB'ı aşıyorsa gövde okunmadan reddedilir, parçalı gövdede 6 MB'a kadar okunur ve sınır aşıldığı anda `413` döner (`body_limit_middleware.dart`) |
| 422 | `OUTSIDE_CAMPUS` | Konum kampüs dışında (Rule 06; sınırın üstü içeride sayılır) |
| 422 | `BUILDING_NOT_FOUND` | Seçilen bina yok |
| 408 | `REQUEST_TIMEOUT` | İstek gövdesi zamanında gelmedi: iki bayt grubu arasında 30 saniyeden uzun sessizlik (toplam süre değil, boşta kalma süresi). Fotoğraf yüklemesi yarıda kesilir ya da takılırsa görülür; kaydedilen yarım dosya silinir |
| 429 | `RATE_LIMITED` | İstek sınırı aşıldı: IP başına dakikada 100 istek, girişte dakikada 5 deneme. `Retry-After` başlığı kaç saniye bekleneceğini söyler. Sunucu proxy arkasındaysa IP, yalnızca `TRUSTED_PROXIES`'teki adreslerden gelen isteklerde `X-Forwarded-For`'dan okunur |
| 500 | `INTERNAL_ERROR` | Beklenmeyen sunucu hatası; ayrıntı yalnızca sunucu günlüğüne yazılır |

## Örnekler

### Giriş

```bash
curl -X POST "http://localhost:8080/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"ayse@ornek.edu","password":"<parola>"}'
```

```json
{ "accessToken": "<erisim-belirteci>", "refreshToken": "<yenileme-belirteci>", "user": { "userId": "5c98741b-64c8-49de-9e68-3d7a2f44802b", "fullName": "Ayşe Yılmaz", "role": "Student" } }
```

Erişim belirteci 15 dakika, yenileme belirteci 7 gün geçerlidir (HS256 JWT). Korumalı isteklerde `Authorization: Bearer <erisim-belirteci>` gönderilir.

### Belirteç yenileme

```bash
curl -X POST "http://localhost:8080/api/auth/refresh" \
  -H "Content-Type: application/json" \
  -d '{"refreshToken":"<yenileme-belirteci>"}'
```

Yanıt girişle aynı biçimdedir. Kullanılan yenileme belirteci iptal edilir; aynı belirteç ikinci kez gönderilirse `401 UNAUTHORIZED`.

### Çıkış

`POST /api/auth/logout`, JSON gövdesi: `{"refreshToken":"<yenileme-belirteci>"}`. Erişim Authorization başlığı gerekmez; yalnızca gövdede gönderilen belirtecin özeti iptal edilir. Başarılı, tekrarlanan ve bilinmeyen belirteç istekleri `204` döner; eksik veya metin olmayan belirteç `400 VALIDATION_ERROR` döner. Sonraki yenileme `401 UNAUTHORIZED` olur. Erişim JWT'si kalan ömrü boyunca geçerlidir. Ayrıntılar: [Güvenlik sınırları](06-security-and-privacy.md).

Python rapor servisinin geçersiz filtreleri de ortak `error.code/message/details` zarfında `400 VALIDATION_ERROR` döner; ham doğrulama girdileri yanıta eklenmez.

### Bildirim oluştur

Fotoğraf yüklemesi için `multipart/form-data` kullanılır (öneri).

```bash
curl -X POST "http://localhost:8080/api/reports" \
  -H "Authorization: Bearer <erisim-belirteci>" \
  -F "category=Ariza" \
  -F "description=B blok 2. kat koridor lambası yanmıyor" \
  -F "locationSource=Gps" -F "latitude=36.5871" -F "longitude=36.1742" -F "place=B Blok 2. kat" \
  -F "photo=@lamba.jpg;type=image/jpeg"
```

Konum izni yoksa `locationSource=Building` ve `buildingId=<bina-id>` gönderilir; `latitude` ve `longitude` gönderilmez.

Konum kampüs sınırının dışındaysa `422 OUTSIDE_CAMPUS` ([Rule 06](03-domain-design.md#kurallar-rules)); sınır `CAMPUS_*` ortam değişkenlerinden okunur. Yalnızca öğrenci oluşturabilir (görevli `403`). Yanıt `201`: `{ "reportId", "status": "Yeni" }`. Zorunlu alan eksikse, `latitude`/`longitude` sayı değilse, fotoğraf JPEG/PNG değilse ya da 5 MB'ı geçiyorsa `400 VALIDATION_ERROR` (`details` alan adı); açıklama 5-500 karakter değilse (`details: "description"`), kategori geçersizse (`details: "category"`), yer tarifi (`place`) 100 karakteri aşarsa (`details: "place"`) ya da koordinat sonlu bir sayı değilse (NaN, sonsuz; `details: "location"`) de `400`. `Building` kaynağında koordinatlar seçilen binadan alınır; bina yoksa `422 BUILDING_NOT_FOUND` ([Rule 06](03-domain-design.md#kurallar-rules)). İstek reddedilirse kaydedilen fotoğraf silinir. Gövde `multipart/form-data` olarak çözülemezse (bozuk ya da eksik biçim) `400 VALIDATION_ERROR` (`details: "body"`); yükleme yarıda kesilir ya da takılırsa `408 REQUEST_TIMEOUT` ve yarım dosya diskte kalmaz.

### Bildirimi üstlen

```bash
curl -X PUT "http://localhost:8080/api/reports/d4816d0a-cd8e-4442-98c0-65d3ba11be70/assignment" \
  -H "Authorization: Bearer <erisim-belirteci>"
```

Başarılıysa `200` ve `{ "reportId", "status": "Ustlenildi", "assigneeId" }`. Yalnızca görevli üstlenebilir (öğrenci `403`); bildirim yoksa `404`, kimlik UUID değilse `400`. Bildirim `Yeni` değilse ya da iki görevli aynı anda basıp başkası önce üstlendiyse ([Rule 02](03-domain-design.md#kurallar-rules)):

```json
{ "error": { "code": "CONFLICT", "message": "Bildirim zaten üstlenilmiş.", "details": "Bildirim zaten üstlenilmiş veya çözülmüş" } }
```

### Çözüldü işaretle

```bash
curl -X PUT "http://localhost:8080/api/reports/d4816d0a-cd8e-4442-98c0-65d3ba11be70/resolution" \
  -H "Authorization: Bearer <erisim-belirteci>" \
  -F "note=Lamba değiştirildi." \
  -F "resolutionPhoto=@sonuc.jpg;type=image/jpeg"
```

Sonuç fotoğrafı zorunludur (`multipart/form-data`; alanlar `resolutionPhoto` ve isteğe bağlı `note`, en fazla 500 karakter, aşarsa `400 VALIDATION_ERROR` ve `details: "note"`); fotoğraf yoksa, JPEG/PNG değilse ya da 5 MB'ı geçiyorsa `400 VALIDATION_ERROR` (`details: "resolutionPhoto"`). Yalnızca bildirimi üstlenen görevli çözebilir, başka görevli `403` ([Rule 03](03-domain-design.md#kurallar-rules)); bildirim `Ustlenildi` değilse `409 INVALID_TRANSITION`. Fotoğrafın türü dosyanın ilk baytlarından anlaşılır ve EXIF bilgisi silinerek kaydedilir; istek reddedilirse kaydedilen fotoğraf silinir. Gövde bozuksa `400 VALIDATION_ERROR` (`details: "body"`), yükleme yarıda kesilir ya da takılırsa `408 REQUEST_TIMEOUT` (oluşturma ucuyla aynı). Başarılıysa `200`, `{ "reportId", "status": "Cozuldu" }`; öğrenci için `ReportResolved` bildirimi aynı işlemde oluşur ([Rule 04](03-domain-design.md#kurallar-rules)).

### Bildirimlerim

```bash
curl "http://localhost:8080/api/me/notifications?page=1&pageSize=20" \
  -H "Authorization: Bearer <erisim-belirteci>"
```

```json
{
  "unreadCount": 1,
  "items": [
    {
      "notificationId": "8a1f0c3e-5b7d-4c21-9e4a-2f6b7d9c1a10",
      "reportId": "d4816d0a-cd8e-4442-98c0-65d3ba11be70",
      "type": "ReportResolved",
      "message": "Bildiriminiz çözüldü.",
      "createdAt": "2026-10-02T11:40:00.000Z",
      "readAt": null
    }
  ],
  "page": 1,
  "pageSize": 20
}
```

Hiç bildirim yoksa `items` boş dizi, `unreadCount` 0 döner. Yalnızca öğrenci (görevli `403`) ve yalnızca kendi bildirimleri (Rule 01). `unreadOnly=true` verilirse yalnızca okunmamış bildirimler döner (varsayılan `false`). `page` 1'den küçük, `pageSize` 1-100 dışında ya da `unreadOnly` `true`/`false` dışında ise `400`. Toplam sayı (`total`) depoda henüz yok.

`PUT /api/me/notifications/{id}/read`: `200 { "notificationId", "read": true }`. Bildirim yoksa ya da başkasınınsa `404 NOT_FOUND` (var olduğu belli edilmez). İkinci kez okundu yapmak ilk okunma zamanını değiştirmez.

### Bina listesi

`GET /api/buildings` (giriş yapmış herkes): ada göre sıralı. Bina yoksa `items` boş dizi; belirteç yoksa `401`.

```json
{
  "items": [
    {
      "buildingId": "a0000000-0000-4000-8000-000000000003",
      "name": "B Blok",
      "latitude": 36.5871,
      "longitude": 36.1742
    }
  ]
}
```

`GET /api/buildings/{id}` (giriş yapmış herkes): `{ "buildingId", "name", "latitude", "longitude" }`. Bina yoksa ya da kimlik UUID değilse `404 NOT_FOUND`.

### Bildirim listesi

`GET /api/reports` (görevli; `assignee=me` ile yalnızca kendi üstlendikleri) ve `GET /api/me/reports` (öğrenci; yalnızca kendi bildirimleri) aynı biçimde döner. `buildingName`, `photoUrl` ve `assigneeId` değerleri henüz yoksa `null` olabilir.

```json
{
  "items": [
    {
      "reportId": "d4816d0a-cd8e-4442-98c0-65d3ba11be70",
      "category": "Ariza",
      "description": "B blok 2. kat koridor lambası yanmıyor",
      "status": "Yeni",
      "place": "B blok 2. kat",
      "buildingName": null,
      "photoUrl": "/files/d4816d0a-cd8e-4442-98c0-65d3ba11be70/3f9a0c1e5b7d42a8916e0b2c4d6f8a10.jpg",
      "assigneeId": null,
      "createdAt": "2026-10-02T09:15:00.000Z"
    }
  ],
  "page": 1,
  "pageSize": 20,
  "total": 1
}
```

`place` alanı boş olabileceği için liste yanıtlarında `null` dönebilir.

`GET /api/reports/{id}` yanıtında aynı temel bildirim alanlarına `history` eklenir. Her geçmiş öğesinde `status`, `changedAt` ve nullable `note` bulunur. Bildirim çözüldüyse `resolutionPhotoUrl` ve `resolutionNote` da bulunur.

```json
{
  "reportId": "d4816d0a-cd8e-4442-98c0-65d3ba11be70",
  "category": "Ariza",
  "description": "B blok 2. kat koridor lambası yanmıyor",
  "status": "Cozuldu",
  "place": "B blok 2. kat",
  "buildingName": "B Blok",
  "photoUrl": "/files/d4816d0a-cd8e-4442-98c0-65d3ba11be70/3f9a0c1e5b7d42a8916e0b2c4d6f8a10.jpg",
  "createdAt": "2026-10-02T09:15:00.000Z",
  "history": [
    {
      "status": "Yeni",
      "changedAt": "2026-10-02T09:15:00.000Z",
      "note": null
    },
    {
      "status": "Cozuldu",
      "changedAt": "2026-10-02T11:40:00.000Z",
      "note": "Lamba değiştirildi."
    }
  ],
  "resolutionPhotoUrl": "/files/d4816d0a-cd8e-4442-98c0-65d3ba11be70/7c2e4a6b8d0f41359a7b9c1d3e5f7a92.jpg",
  "resolutionNote": "Lamba değiştirildi."
}
```

Öğrenci `GET /api/reports`'a, görevli `GET /api/me/reports`'a istek atarsa `403 FORBIDDEN`; `page`/`pageSize` sayı değilse ya da aralık dışındaysa `400 VALIDATION_ERROR`.

### Fotoğraf sunumu

`GET /files/{reportId}/{ad}` (giriş gerekir): bildirimin `photoUrl` ya da `resolutionPhotoUrl` adresindeki fotoğrafı bayt olarak döner. İki fotoğraf da bildirimin kimliğiyle klasörlenir; sunucu oluşturmada kimliği fotoğrafı kaydetmeden önce üretir, bu yüzden adres her zaman `/files/<reportId>/<ad>` biçimindedir (#304). `Content-Type` uzantıdan (`image/jpeg` ya da `image/png`), `Cache-Control: no-store`; dosya belleğe alınmadan akıtılır. (`file_endpoints.dart` `private` yazar; `server.dart`'taki middleware sırasında dıştaki `securityHeaders` bu değeri `no-store` ile değiştirir.) Yetki Rule 01'dir ve bildirim detayındakiyle aynı kullanım senaryosundadır: öğrenci yalnızca kendi bildiriminin, görevli her bildirimin fotoğrafını görür. Adres o bildirimin fotoğraf adreslerinden biri değilse, dosya yoksa ya da kullanıcı yetkili değilse hepsi aynı `404 NOT_FOUND` döner; böylece başkasının dosyasının var olup olmadığı öğrenilemez. `..` gibi yol aşma denemeleri de `404` alır. Giriş yapmamış istek `401`.

### Bildirim detayı

`GET /api/reports/{id}` (öğrenci yalnızca kendi bildirimini, görevli hepsini görür; Rule 01): `reportId`, `category`, `description`, `status`, `place`, `buildingName`, `photoUrl`, `createdAt` ve eskiden yeniye `history: [{ "status", "changedAt", "note" }]`. Bildirim çözüldüyse ayrıca `resolutionPhotoUrl` ve `resolutionNote`. Kimlik UUID değilse, bildirim yoksa ya da öğrencinin değilse `404 NOT_FOUND` (öğrenci başkasının bildiriminin var olup olmadığını öğrenemez).

`place` alanı boş olabilir ve bu nedenle bu uçta da `null` dönebilir.

```json
{
  "reportId": "d4816d0a-cd8e-4442-98c0-65d3ba11be70",
  "category": "Ariza",
  "description": "B blok 2. kat koridor lambası yanmıyor",
  "status": "Cozuldu",
  "place": "B blok 2. kat",
  "buildingName": null,
  "photoUrl": "/files/d4816d0a-cd8e-4442-98c0-65d3ba11be70/3f9a0c1e5b7d42a8916e0b2c4d6f8a10.jpg",
  "createdAt": "2026-10-02T09:15:00.000Z",
  "history": [
    { "status": "Yeni", "changedAt": "2026-10-02T09:15:00.000Z", "note": null },
    { "status": "Ustlenildi", "changedAt": "2026-10-02T10:00:00.000Z", "note": null },
    { "status": "Cozuldu", "changedAt": "2026-10-02T11:00:00.000Z", "note": "Ampul değişti" }
  ],
  "resolutionPhotoUrl": "/files/d4816d0a-cd8e-4442-98c0-65d3ba11be70/7c2e4a6b8d0f41359a7b9c1d3e5f7a92.jpg",
  "resolutionNote": "Ampul değişti"
}
```

Her yanıtta güvenlik başlıkları bulunur: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'`, `Referrer-Policy: no-referrer`, `Strict-Transport-Security` (yalnızca HTTPS'te etkili; yerelde HTTP ile yok sayılır), `Cache-Control: no-store`.

Her yanıtta `X-Request-Id` başlığı da vardır; sunucu günlüğünde aynı istek bu kimlikle bulunur. Sunucu her isteği tek satır JSON olarak günlüğe yazar (`time`, `level`, `requestId`, `method`, `path`, `status`, `durationMs`); sorgu, başlık ve gövde günlüğe yazılmaz.

Giriş gerektiren adreslerde veriyi değiştiren istekler (`POST`, `PUT`, `PATCH`, `DELETE`) ayrıca denetim kaydına yazılır: `{"audit":true,"userId","method","path","status"}`. Okuma (`GET`) istekleri denetim kaydına girmez.

Yanıt gövdeleri örnektir; gerçek alanlar geliştirme sırasında bu dokümanla birlikte güncellenir.
