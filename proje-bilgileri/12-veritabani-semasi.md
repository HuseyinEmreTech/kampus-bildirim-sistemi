---
title: Veritabanı Şeması
durum: Güncel
son-guncelleme: 2026-12-22
---

# Veritabanı Şeması

← [İndeks](00-index.md) · [Domain tasarımı](03-domain-design.md) · [Mimari](02-architecture-overview.md)

PostgreSQL 16'daki altı tablo ve aralarındaki ilişkiler. Kaynak: `db/migrations/V1__init.sql` ve onu değiştiren `V2`-`V5` (aşağıda "Şemayı değiştiren migration'lar"). Diyagram, V1-V5 uygulanmış **son hâli** gösterir ve 03 numaralı dokümandadır. Alanların anlamı ve iş kuralları: [Domain tasarımı](03-domain-design.md).

Diyagram [Domain tasarımı](03-domain-design.md) içindedir (ER diyagramı bölümü); bu sayfa onu tamamlar.

## İlişkiler

| Tablo | Alan | Gösterdiği | Boş olabilir mi | Anlamı |
| --- | --- | --- | --- | --- |
| `sessions` | `user_id` | `users` | Hayır | Oturumun sahibi |
| `reports` | `reporter_id` | `users` | Hayır | Bildirimi açan öğrenci |
| `reports` | `assignee_id` | `users` | Evet | Üstlenen görevli; `Yeni` iken boş |
| `reports` | `building_id` | `buildings` | Evet | Konum kaynağı `Building` ise zorunlu (`building_id IS NOT NULL`); `Gps` iken boş olmasını engelleyen kısıt yok (kısıt tek yönlü) |
| `status_history` | `report_id` | `reports` | Hayır | Hangi bildirimin geçmişi |
| `status_history` | `changed_by` | `users` | Hayır | Durumu değiştiren kişi |
| `notifications` | `user_id` | `users` | Hayır | Haberi alan kişi |
| `notifications` | `report_id` | `reports` | Hayır | Haberin konusu olan bildirim |

`notifications` tablosunda `(report_id, type)` birlikte tekildir. Tek haber türü (`ReportResolved`) olduğu için bir bildirim için en fazla bir "çözüldü" haberi yazılabilir (Rule 04). Diyagramda bu ilişki "sıfır ya da çok" olarak çizildi, çünkü tekillik iki alanın birleşimine bağlı; yeni haber türü eklenirse ilişki değişmez.

## Veritabanının kendisinin denetlediği kurallar

Bu kısıtlar bir kod hatası kuralı atlasa bile bozuk satırın kaydedilmesini engeller. Asıl denetim domain ve servislerdedir ([Kurallar](03-domain-design.md#kurallar-rules)).

| Kural | Kısıt | Nerede |
| --- | --- | --- |
| Rule 04: çözülen bildirimde sonuç fotoğrafı zorunlu, diğer durumlarda boş | `reports` üzerinde CHECK: `Cozuldu` ⇔ `resolved_at` ve sonuç fotoğrafı alanlarının dolu olması | V1 |
| Rule 04: bildirene bir kez haber | `UNIQUE (report_id, type)` | V1 |
| Rule 05: durum geçmişine yalnızca geçerli geçişler yazılır (oluşma → `Yeni` → `Ustlenildi` → `Cozuldu`) | `status_history_valid_transition` | V5 |
| Rule 06: bina kaynaklı konumda bina zorunlu | `reports` üzerinde CHECK: `location_source <> 'Building' OR building_id IS NOT NULL` | V1 |
| Rule 07: fotoğraf en fazla 5 MB (5242880 bayt), yalnızca jpeg/png | `photo_content_type` CHECK; `reports_photo_size_max`, `reports_resolution_photo_size_max` | V1, V5 |
| `Yeni` iken görevli ve üstlenme zamanı boş, diğer durumlarda dolu | `reports` üzerinde iki CHECK | V1 |
| Zamanlar sırayla ilerler: oluşma ≤ üstlenme ≤ çözülme | `reports_taken_after_created`, `reports_resolved_after_taken` | V5 |
| E-posta büyük/küçük harf fark etmeden tekil | `UNIQUE (email)` ve `users_email_lower_key` (`lower(email)`) | V1, V3 |
| E-postada tam bir `@` ve iki yanında boşluksuz metin | `users_email_format` | V5 |
| Oturum, oluşmasından sonra sona erer | `sessions` üzerinde CHECK: `expires_at > created_at` | V1 |
| Refresh token tekrar etmez | `sessions.refresh_token_hash` UNIQUE | V1 |
| Ad soyad 3-100, bina adı 2-100, açıklama 5-500 karakter | `char_length(...)` CHECK'leri (`users.full_name`, `buildings.name`, `reports.description`) | V1 |
| Bina adı tekil | `buildings.name` UNIQUE | V1 |
| Enum değerleri: rol, kategori, konum kaynağı, durum, haber türü | `IN (...)` CHECK'leri (`users.role`, `reports.category`, `reports.location_source`, `reports.status`, `status_history.from_status`/`to_status`, `notifications.type`) | V1 |
| Yeni bildirim `Yeni` durumunda başlar | `reports.status` DEFAULT `'Yeni'` | V1 |
| Enlem -90..90, boylam -180..180 | `buildings` ve `reports` üzerinde `latitude`/`longitude` CHECK'leri | V1 |
| Fotoğraf boyutu sıfırdan büyük | `photo_size_bytes > 0`, `resolution_photo_size_bytes > 0` | V1 |

## İndeksler

| İndeks | Tablo ve alanlar | Hangi sorgu için | Migration |
| --- | --- | --- | --- |
| `idx_sessions_user` | `sessions (user_id)` | Kullanıcının oturumları | V1 |
| `idx_reports_status_created` | `reports (status, created_at DESC)` | Duruma göre süzülen liste | V1 |
| `idx_reports_assignee` | `reports (assignee_id)`, yalnızca dolu olanlar | Görevlinin üstlendikleri | V1 |
| `idx_reports_reporter` | `reports (reporter_id)` | Öğrencinin bildirimleri | V1 |
| `idx_reports_created` | `reports (created_at DESC, report_id DESC)` | Süzgeçsiz ya da kategoriye göre liste; yeniden eskiye sıralı ilk sayfa | V4 |
| `idx_status_history_report` | `status_history (report_id, changed_at)` | Bildirimin durum geçmişi | V1 |
| `idx_notifications_user_read` | `notifications (user_id, read_at)` | Kullanıcının okunmamış haberleri | V1 |

## Şemayı değiştiren migration'lar

| Migration | Değişiklik |
| --- | --- |
| `V1__init.sql` | Altı tablo, kısıtlar ve indeksler |
| `V2__status_history_ilk_durum.sql` | `status_history.from_status` boş olabilir: bildirimin oluşması (boş → `Yeni`) da geçmişe yazılır |
| `V3__email_buyuk_kucuk_harf_tekil.sql` | `lower(email)` üzerinde tekil indeks |
| `V4__bildirim_tarih_indeksi.sql` | `idx_reports_created` |
| `V5__kural_kisitlari.sql` | Fotoğraf boyutu üst sınırı, zaman sırası, geçerli durum geçişi ve e-posta biçimi kısıtları (tek transaction içinde) |

Migration'ları bir araç izlemez; yalnızca veri klasörü boşken, ilk açılışta çalışırlar. Yerelde `compose.yaml` klasörü `docker-entrypoint-initdb.d`'ye bağlar; canlıda `compose.prod.yaml` `db/prod/ilk-kurulum.sh`'i çalıştırır, o da `V*.sql` dosyalarını sürüm sırasıyla uygular ve sunucu için yalnız `SELECT, INSERT, UPDATE, DELETE` yetkili kısıtlı kullanıcıyı (`APP_DB_USER`) açar. Var olan bir veritabanına yeni migration elle uygulanır.

## Doğrulama

- Diyagramdaki tablo ve alan adları, `V1`-`V5` temiz bir PostgreSQL'e uygulandıktan sonra `information_schema` ile karşılaştırıldı (1 Aralık 2026, PostgreSQL 18; CI'ın kullandığı sürüm 16, orada ayrıca denenmedi).
- Mermaid diyagramı GitHub'da çiziliyor (2 Aralık 2026, `docs/229-er-diyagrami` dalında dosya açılarak görüldü: altı tablo kutusu ve ilişki çizgileri). Küçük bir pencerede alan adları okunamadı; ayrıntı için diyagramı büyütmek gerekir.
- `reports.photo_url` ve `resolution_photo_url` için biçim kısıtı veritabanında yoktur; adresin sunucunun ürettiği biçimde olması uygulama ve seed testleriyle sağlanır.
- Diyagramdaki 21 `varchar` kolonunun uzunluğu `information_schema.columns.character_maximum_length` ile karşılaştırıldı, hepsi uyumlu (9 Aralık 2026, PostgreSQL 18). Diğer tipler (`uuid`, `timestamptz`, `double` vb.) uzunluksuzdur.
