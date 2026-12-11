---
title: Domain Tasarımı
durum: Taslak
son-guncelleme: 2026-12-10
---

# Domain Tasarımı

← [İndeks](00-index.md)

## Durum akışı

Örnek veride de her bildirimin ilk geçmiş satırı `from_status = NULL`, `to_status = 'Yeni'`, `changed_by = reporter_id` ve `changed_at = created_at` değerlerini taşır. `db/seed/001_ornek.sql` ile `002_demo.sql`, var olan geçişleri koruyarak yalnız eksikleri ekler; yeniden çalıştırmak satır sayısını artırmaz. Açılış, zaman ve tekrar yükleme kontrolleri `packages/infrastructure/test/seed/demo_seed_test.dart` içindedir (#233).

```mermaid
stateDiagram-v2
    [*] --> Yeni
    Yeni --> Ustlenildi: görevli "ilgileniyorum" der
    Ustlenildi --> Cozuldu: üstlenen görevli çözüldü işaretler
    Cozuldu --> [*]: öğrenciye "çözüldü" bildirimi gider
```

`Cozuldu` son durumdur. Puan, yorum, `Kapandi` durumu ve yeniden açma ilk sürümde yoktur.

## User (Entity)

| Alan | Tip | Açıklama | Örnek | Kural |
| --- | --- | --- | --- | --- |
| userId | Guid | Benzersiz kimlik | 5c98741b-... | Tekrar etmez |
| fullName | Text | Ad soyad | Ayşe Yılmaz | 3-100 karakter |
| email | Text | Giriş e-postası | ayse@ornek.edu | Geçerli biçim, büyük/küçük harf fark etmeden benzersiz |
| role | Role | Rol | Student | `Student` veya `Staff` |

## Report (Aggregate root)

| Alan | Tip | Açıklama | Kural |
| --- | --- | --- | --- |
| reportId | Guid | Benzersiz kimlik | |
| reporterId | Guid | Bildiren öğrenci | Zorunlu |
| assigneeId | Guid? | Üstlenen görevli | Sadece `Staff`; `Yeni` iken boş |
| category | Category | Sorun türü | `Ariza`, `Temizlik`, `Guvenlik`, `Diger` |
| description | Text | Açıklama | 5-500 karakter |
| photo | Photo | Fotoğraf | Zorunlu; jpeg veya png, en fazla 5 MB |
| location | Location | Konum | Zorunlu; kampüs sınırları içinde |
| status | ReportStatus | Durum | Yalnızca diyagramdaki geçişler |
| createdAt | DateTime | Oluşma zamanı | Sunucu atar |
| takenAt | DateTime? | Üstlenme zamanı | Üstlenince dolar |
| resolvedAt | DateTime? | Çözülme zamanı | Çözülünce dolar |
| resolutionPhoto | Photo? | Görevlinin çektiği sonuç fotoğrafı | `Cozuldu` iken **zorunlu**; diğer durumlarda boş |
| resolutionNote | Text? | Görevlinin notu | İsteğe bağlı, en fazla 500 karakter |

### Photo (Value object)

| Alan | Tip | Kural |
| --- | --- | --- |
| url | Text | Zorunlu; sunucunun ürettiği dosya adı |
| contentType | Text | `image/jpeg` veya `image/png` |
| sizeBytes | Int | En fazla 5 MB |

### Location (Value object)

| Alan | Tip | Kural |
| --- | --- | --- |
| latitude | Double | -90..90 |
| longitude | Double | -180..180 |
| place | Text? | En fazla 100 karakter (bina, kat, oda) |
| source | LocationSource | `Gps` veya `Building` |
| buildingId | Guid? | `Building` kaynağında zorunlu; konum binanın merkez koordinatıdır |

Konum GPS ile alınır; kullanıcı konum iznini vermezse bina listesinden seçer. İki durumda da sınır kontrolü sunucuda yapılır; istemciden gelen koordinata güvenilmez.

Kampüs sınırı bir dikdörtgen olarak yapılandırma dosyasında tutulur; koda gömülmez. Koordinatlar bu alanın dışındaysa bildirim oluşturulmaz.

## Building (Entity)

Konum izni verilmediğinde seçilen kampüs binası. Seed veriden yüklenir; ilk sürümde düzenleme ekranı yoktur.

| Alan | Tip | Kural |
| --- | --- | --- |
| buildingId | Guid | Benzersiz |
| name | Text | 2-100 karakter, benzersiz |
| latitude, longitude | Double | Kampüs sınırı içinde |

Gerçek kampüs sınırı ve bina listesi hafta 3'te belirlenir (Çağdaş Kemal Ağca); o zamana kadar örnek değerler kullanılır.

## Notification (Entity)

Öğrenciye sistem içinde gösterilen haber. İlk sürümde tek tür: `ReportResolved`.

| Alan | Tip | Kural |
| --- | --- | --- |
| notificationId | Guid | Benzersiz |
| userId | Guid | Sorunu bildiren öğrenci |
| reportId | Guid | Zorunlu |
| type | NotificationType | `ReportResolved` |
| LocationSource | `Gps`, `Building` |
| message | Text | En fazla 200 karakter |
| createdAt | DateTime | Sunucu atar |
| readAt | DateTime? | Okununca dolar |

## StatusHistory (Entity)

Her durum değişimi denetim izi olarak kaydedilir: `reportId`, `from`, `to`, `changedBy`, `changedAt`, `note`.

## Enum'lar

| Enum | Değerler |
| --- | --- |
| Role | `Student`, `Staff` |
| Category | `Ariza`, `Temizlik`, `Guvenlik`, `Diger` |
| ReportStatus | `Yeni`, `Ustlenildi`, `Cozuldu` |
| NotificationType | `ReportResolved` |

## Veritabanı şeması (ER diyagramı)

Altı tablo ve ilişkileri (V1-V5 uygulanmış son hâl). Kısıtlar, indeksler, migration listesi ve doğrulama notları: [Veritabanı şeması](12-veritabani-semasi.md).

```mermaid
erDiagram
    users ||--o{ sessions : "oturum açar"
    users ||--o{ reports : "bildirir (reporter_id)"
    users |o--o{ reports : "üstlenir (assignee_id)"
    buildings |o--o{ reports : "bina kaynaklı konum"
    reports ||--o{ status_history : "geçmişi"
    users ||--o{ status_history : "değiştirir (changed_by)"
    users ||--o{ notifications : "haber alır"
    reports ||--o{ notifications : "haberin konusu"

    users {
        uuid user_id PK
        varchar(100) full_name "3-100 karakter"
        varchar(254) email UK "büyük/küçük harf fark etmez"
        varchar(255) password_hash "bcrypt"
        varchar(10) role "Student | Staff"
        timestamptz created_at
    }

    sessions {
        uuid session_id PK
        uuid user_id FK
        varchar(255) refresh_token_hash UK "yalnızca hash"
        timestamptz created_at
        timestamptz expires_at "created_at'ten sonra"
        timestamptz revoked_at "boşsa geçerli"
    }

    buildings {
        uuid building_id PK
        varchar(100) name UK "2-100 karakter"
        double latitude "-90..90"
        double longitude "-180..180"
    }

    reports {
        uuid report_id PK
        uuid reporter_id FK
        uuid assignee_id FK "Yeni iken boş"
        varchar(20) category "Ariza | Temizlik | Guvenlik | Diger"
        varchar(500) description "5-500 karakter"
        varchar(500) photo_url
        varchar(50) photo_content_type "image/jpeg | image/png"
        bigint photo_size_bytes "en çok 5 MB"
        double latitude
        double longitude
        varchar(100) place "isteğe bağlı, yer tarifi"
        varchar(10) location_source "Gps | Building"
        uuid building_id FK "Building kaynağında zorunlu"
        varchar(20) status "Yeni | Ustlenildi | Cozuldu"
        timestamptz created_at
        timestamptz taken_at
        timestamptz resolved_at
        varchar(500) resolution_photo_url "Cozuldu iken zorunlu"
        varchar(50) resolution_photo_content_type
        bigint resolution_photo_size_bytes "en çok 5 MB"
        varchar(500) resolution_note "en çok 500 karakter"
    }

    status_history {
        uuid status_history_id PK
        uuid report_id FK
        varchar(20) from_status "oluşmada boş"
        varchar(20) to_status
        uuid changed_by FK
        timestamptz changed_at
        varchar(500) note
    }

    notifications {
        uuid notification_id PK
        uuid user_id FK
        uuid report_id FK
        varchar(20) type "ReportResolved"
        varchar(200) message "en çok 200 karakter"
        timestamptz created_at
        timestamptz read_at "boşsa okunmadı"
    }
```

`PK` birincil anahtar, `FK` yabancı anahtar, `UK` tekil. Bütün anahtarlar `UUID` ve veritabanı üretir (`gen_random_uuid()`). Tablolar arasındaki çizgilerde `||` "tam bir", `o{` "sıfır ya da çok", `|o` "sıfır ya da bir" demektir.

## Kurallar (Rules)

| Kod | Kural |
| --- | --- |
| Rule 00 | Yalnızca `Staff` bildirimi üstlenebilir ve çözüldü işaretleyebilir. |
| Rule 01 | `Student` yalnızca kendi bildirimlerini ve kendi "çözüldü" bildirimlerini görür. |
| Rule 02 | Bir bildirimi aynı anda tek görevli üstlenir; ikinci istek `409` ile reddedilir. Veritabanında koşullu güncelleme ile sağlanır (`WHERE assignee_id IS NULL AND status = 'Yeni'`). |
| Rule 03 | Çözüldü işaretini yalnızca üstlenen görevli yapar. |
| Rule 04 | Çözüldü işaretlemek için **sonuç fotoğrafı zorunludur** (Rule 07 kuralları geçerli). `Cozuldu` olunca sorunu bildiren öğrenciye bir kez "çözüldü" bildirimi oluşur; öğrenci sonuç fotoğrafını bildirim detayında görür. Durum değişimi, durum geçmişi ve bildirim aynı işlemde (transaction) yazılır. |
| Rule 05 | Durum geçişleri diyagram dışına çıkamaz; geçersiz geçiş hata döner. |
| Rule 06 | Konum kampüs dışındaysa bildirim oluşturulmaz. Bina kaynağında konum, kayıtlı bina koordinatıdır; listede olmayan bina reddedilir. |
| Rule 07 | Fotoğraf yalnızca jpeg veya png, en fazla 5 MB; dosya adını sunucu üretir; EXIF verisi temizlenir. |

## Örnek veri (sahte)

```json
{
  "reportId": "d4816d0a-cd8e-4442-98c0-65d3ba11be70",
  "reporterId": "5c98741b-64c8-49de-9e68-3d7a2f44802b",
  "assigneeId": null,
  "category": "Ariza",
  "description": "B blok 2. kat koridor lambası yanmıyor",
  "photo": { "url": "/files/lamba.jpg", "contentType": "image/jpeg", "sizeBytes": 812345 },
  "location": { "latitude": 36.5871, "longitude": 36.1742, "place": "B Blok 2. kat" },
  "status": "Yeni",
  "createdAt": "2026-10-02T09:15:00Z",
  "takenAt": null,
  "resolvedAt": null
}
```

Koordinatlar örnektir; gerçek kampüs sınırı değildir.

## Test edilecekler

- Her kural için en az bir test (yanlış rol, geçersiz geçiş, kampüs dışı konum, bilinmeyen bina, sonuç fotoğrafı olmadan çözme, ikinci görevli).
- Sıfır veri testi: hiç bildirim yokken listeler boş döner.
- Yarış durumu testi: iki görevli aynı anda üstlenmeye çalışınca yalnızca biri başarılı olur.
