# Web istemcisi (HTML/CSS/JS)

[ADR-04](../proje-bilgileri/adr/04-cok-dilli-web-ve-servisler.md) kararıyla açılan ayrı web istemcisi. Dart çekirdeğinin REST API'sini ([05-api-design](../proje-bilgileri/05-api-design.md)) tüketir. Sahibi: Murat Yaman (#90).

Bağımlılık, derleme adımı veya paket yöneticisi yok: düz HTML, CSS ve ES modülleri.

## Dosyalar

| Dosya | Ne yapar |
| --- | --- |
| `index.html`, `js/login-page.js` | Giriş ekranı; başarılı girişte `next` ile gelinen sayfaya döner |
| `reports.html`, `js/reports-page.js` | Bildirim listesi: durum, kategori ve bina filtresi (#160, #338), sayfalama. Görevli kartta "Yeni" bildirimi üstlenir, kendi üstlendiğini sonuç fotoğrafı ve notla çözer (#177) |
| `detail.html`, `js/detail-page.js` | Bildirim detayı: açıklama, kategori, durum, durum geçmişi, çözüm notu; bulunamayan bildirim için mesaj. Fotoğraf alanları şimdilik boş: bağlama #332'de, #178 birleşince. Listedeki karttan "Ayrıntı" ile açılır |
| `js/api.js` | API istemcisi; Bearer belirteci ekler, 401'de bir kez yeniler, olmazsa girişe yönlendirir |
| `js/token-store.js` | Belirteçleri `sessionStorage`'da tutar (sekme kapanınca oturum biter) |
| `js/reports.js` | Filtre okuma, kart, boş/hata durumu ve sayfalama çizimi; Üstlen düğmesi, Çöz formu ve fotoğrafın istemci denetimi |
| `js/photo.js` | Fotoğrafı `getBlob` ile Bearer belirteciyle indirip `img` içinde gösterir (`<img src>` başlık gönderemez); sayfadan çıkınca bellekten bırakır. Detay sayfasına bağlanması #178'den sonra |
| `js/session.js` | Sayfaların paylaştığı depo, istemci ve yönlendirme |
| `js/config.js` | Sunucu adresi, sayfa boyutu, fotoğraf (5 MB, JPEG/PNG) ve not (500 karakter) sınırları |
| `tests/` | Tarayıcıda çalışan bağımlılıksız DOM ve API testleri |

## Çalıştırma

1. Veritabanını ve çekirdek sunucuyu ana [README](../README.md) adımlarıyla çalıştır; sunucu `http://localhost:8080` adresinde açılır.
2. `web/` klasörünü herhangi bir statik sunucuyla aç (ör. VS Code "Live Server" eklentisi veya `web/` içinde `python -m http.server 8000`). ES modülleri `file://` üzerinden yüklenmez.
3. Seed hesaplarıyla giriş yap (parolalar `db/seed/001_ornek.sql` başında). Liste yalnızca görevli rolüne açıktır.

Sunucu adresi `js/config.js` içinde seçilir: sayfa düz HTTP ile bir porttan açıldıysa (yerel geliştirme: `localhost:8000`, `127.0.0.1:8000`, Live Server `5500`) aynı bilgisayarın `8080` portu, HTTPS altında (canlı) boş yani aynı adres. Yerelde web, sunucudan farklı bir porttan açıldığı için tarayıcı CORS kuralı uygular: çekirdek yalnızca `.env` içindeki `CORS_ORIGINS` listesindeki adreslere izin verir (`.env.example`'da `http://localhost:8000`). Web'i başka bir portta açarsan o adresi `CORS_ORIGINS`'e ekleyip sunucuyu yeniden başlat; yoksa istekler tarayıcıda engellenir.

**Gerçek sunucuda denendi (3 Kasım 2026, yerel PostgreSQL 16.15 + seed):** görevli girişi, liste, durum ve kategori filtresi, boş sonuç, sayfalama, 401'de belirteç yenileme, iki belirteç de geçersizken girişe yönlendirme, yanlış parola ve öğrencinin `403` mesajı.

**Üstlenme ve çözme gerçek sunucuda denendi (12 Aralık 2026, canlı compose, `web/` `localhost:8000`'de):** görevli "Yeni" bildirimi üstlendi ("Bildirimi üstlendin."), fotoğrafsız çözmede istek gitmedi ("Sonuç fotoğrafı zorunlu."), PNG ve notla çözüldü ("Bildirim çözüldü.") ve bildirim "Çözüldü" filtresinde göründü.

## Canlıda (aynı adresten)

`compose.prod.yaml`'ın `https` profilinde Caddy web'i ve API'yi aynı adresten sunar (`Caddyfile`): `/` → `web/`, `/api/*`, `/files/*` ve `/health` → sunucu, `/api/reports/export*` → Python servisi, `/api/stats/*` → C# servisi. CORS ayarı gerekmez.

Elle doğrulama (`git pull` sonrası `docker compose -f compose.prod.yaml --profile https --profile servisler up -d --build`, sonra `docker compose -f compose.prod.yaml restart caddy`):

1. `https://<alan-adı>/` giriş ekranını açmalı; görevli hesabıyla giriş yapınca liste gelmeli.
2. Tarayıcı konsolunda karışık içerik ya da CORS hatası olmamalı.
3. `https://<alan-adı>/health` `200` dönmeli; `https://<alan-adı>/README.md` `404` dönmeli.

## Testler

Statik sunucu açıkken tarayıcıda `tests/index.html` sayfasını aç. Sonuç sayfada listelenir; `body` öğesinin `data-result` alanı `pass` ya da `fail` olur.

## Sunucuyla sözleşme

- `GET /api/reports` yanıtı `{ items, page, pageSize, total }`; her bildirimde konum düz `place` ve `buildingName` alanlarıyla gelir (`packages/server/lib/src/mapper/report_mapper.dart`). Kartta önce `place`, yoksa bina adı gösterilir.
- `GET /api/buildings` yanıtı `{ items: [{ buildingId, name, ... }] }`.
- Liste yalnızca görevli rolüne açıktır; öğrenci girerse `403` için "yalnızca görevliler" mesajı gösterilir.
- `PUT /api/reports/{id}/assignment` gövdesizdir. Başka görevli önce üstlendiyse `409 CONFLICT` döner (Rule 02); kartta "başka bir görevli üstlendi" yazar ve liste yenilenir.
- `PUT /api/reports/{id}/resolution` `multipart/form-data`: `resolutionPhoto` (zorunlu, Rule 04) ve `note` (isteğe bağlı). Fotoğraf yoksa, JPEG/PNG değilse ya da 5 MB'ı aşıyorsa istek hiç gönderilmez; sunucu aynı denetimi yine kendisi yapar. `Content-Type` elle verilmez, sınırı (boundary) tarayıcı yazar.
- **Bina filtresi:** `GET /api/reports?buildingId=` ile süzülür (sunucu tarafı #160). Seçili bina adresten (`?buildingId=`) okunur ve listede seçili görünür; bina listede yoksa ya da bina listesi alınamazsa süzgeç "Tümü"ye döner (#338).
