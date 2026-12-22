---
title: Başlangıç Kuralları - Her Üye İçin
durum: Taslak
son-guncelleme: 2026-12-22
---

# Başlangıç Kuralları - Her Üye İçin

← [İndeks](../00-index.md) · [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md)

Bu doküman hocaya ve ekibe **kim ne yapar, hangi kurallara uyar, nasıl çalışır** özetidir. Her üye baştan sona okur ve imzalar (GitHub issue yorumunda "okudum, anladım" yazar). Görevin adım adım yolu: [Görev adımları](gorev-adimlari.md). Kişi başına işler issue'lardan alındı (`gh issue list --state all --json number,title,assignees,state`, 12 Aralık 2026); "planlanmadı" diye kapatılan issue'lar yazılmadı. 12 Aralık'ta açık olanlar aşağıda "açıktı" diye işaretli; 22 Aralık `gh issue view` kontrolünde kapandıkları satırda belirtilir.

---

## 1. Ortak Kurallar (Herkes İçin)

| Kural | Açıklama |
|-------|----------|
| **Görev adımları harfiyen** | 24 Kasım'dan beri her görev [görev adımlarıyla](gorev-adimlari.md) yürür. Kancaları bir kez kur: `bash scripts/hook-kur.sh`. Commit'ten önce `bash scripts/gorev-kontrol.sh staged`, PR'dan sonra `bash scripts/gorev-kontrol.sh pr <no>`. `--no-verify` kullanılmaz. |
| **Kod yazmadan önce plan** | Issue açıklamasını oku → ne yapacağını ve hangi dosyalara dokunacağını yaz → onay al → kodla başla |
| **Küçük PR** | 1 issue = 1 branch = 1 PR. İdeal 300 satırın altı (test dahil). Büyükse böl. |
| **Test önce** | Testler görevle birlikte önce kırmızı yazılır (`test:` commit'i); sonra kodla yeşile çevrilir (`feat:`/`fix:`). Kabul testleri ilgili paketin `test/kabul/` klasöründedir. |
| **CI yeşil olmadan merge yok** | CI'daki `kontrol` işi: `dart format`, `dart analyze --fatal-infos`, mimari test, Dart paket testleri, Flutter testleri. Ayrıca "Görev adımları", E2E, PostgreSQL, Python, C#, web testleri ve SonarCloud. |
| **CODEOWNER onayı** | Değiştirdiğin yolun sahiplerinden biri (`.github/CODEOWNERS`) onaylamazsa merge edilmez. |
| **Kendi hesabınla commit** | Başkası adına commit atma. Hoca GitHub geçmişinden kimin ne yaptığını görür. |
| **Her hafta en az 1 PR** | Her üyenin her hafta Pazar 23:59'a kadar en az bir PR'ı birleşmiş olur; PR'ı Cuma'ya kadar aç. |
| **Günlük rapor** | Çalıştığın her gün `proje-bilgileri/ekip/raporlar/<kullanıcı-adın>/YYYY-MM-DD.md` yaz (klasörün varsa onu kullan; ad kuralı [görev adımlarıyla](gorev-adimlari.md) uyumlu). Şablon: [`Templates/gunluk-rapor.md`](../Templates/gunluk-rapor.md). |
| **30 dakika kuralı** | Takılırsan issue'a ne denediğini yaz, yardım iste. |
| **Sır/gerçek veri yok** | `.env`, şifre, token, öğrenci verisi repo'ya girmez. |
| **AI kullanım serbest, anlamadan almak yasak** | Çıktıyı oku, doğrula, anla. PR şablonunda araç ve model adı, skill, ne sordun, neyi değiştirdin, neyi anlamadın, geliştirme ortamı ve araç sürümleri yazılır ([Yapay zeka kullanımı](../09-ai-usage.md)). |
| **Anlatabilme kontrolü** | PR review'de en az bir "bu satır neden böyle?" sorusu sorulur, sen cevaplarsın. Hoca sorduğunda anlatabilmelisin. |

---

## 2. Kişiye Özel Kurallar

### 🔴 Hüseyin Emre (@HuseyinEmreTech) - Teknik Lider
**Sahip olduğu yollar (CODEOWNERS):** `packages/domain`, `packages/application`, `packages/contracts`, `test/`, `.github/` (yedek: Ertuğrul), `AGENTS.md`, `CLAUDE.md`, her `pubspec.yaml` ve `analysis_options.yaml`, `sonar-project.properties`; `infrastructure`, `server`, `app`, `db/` ve `compose.yaml` için yedek sahip
**Sorumluluk:** Mimari kararlar, domain kuralları (Rule 00-07), kabul testleri, PR incelemesi, GitHub düzeni, görev adımları ve kontrol betikleri

| Kurallar | Detay |
|----------|-------|
| **Domain/App/Contracts sahibidir** | Bu 3 pakette birleşme için kod sahibi onayı gerekir: Hüseyin Emre ya da yedek sahip Ertuğrul (CODEOWNERS). |
| **Kabul ölçütünü sen yazarsın** | Her kural/USR issue'sunda kabul ölçütünü ve test adlarını yazarsın; testleri görevi alan kişi görevle birlikte önce kırmızı yazar. |
| **Mimari kararı sen verirsin** | ADR taslağı herkes önerebilir, final sen onaylarsın. |
| **PR incelemesi sen yaparsın** | Tüm PR'larda en az 1 "neden böyle?" sorusu sor. Senin PR'ını alana yakın bir ekip üyesi inceler ([görev adımları](gorev-adimlari.md) B bölümü). |
| **Haftalık kayıt sen derlersin** | Birleşen PR'lardan `haftalik/` dosyasını güncelle. |
| **Issue'larındaki işler** | Repo iskeleti (#6), domain çekirdeği (#7), use case'ler (#15), kabul testleri (#16), görev adımları ve `gorev-kontrol` (#234, #243), CI doküman/ADR kontrolleri (#300), canlı compose ve fotoğraf hataları (#295, #304), ADR-09 (#301). |

---

### 🔵 Ertuğrul Pekdemir (@ertrlpkdmr) - Backend Infrastructure
**Sahip olduğu yollar (CODEOWNERS):** `packages/infrastructure`, `db/`, `compose.yaml`, `.env.example`; domain, application, contracts, `test/` ve `.github/` için yedek sahip
**Sorumluluk:** PostgreSQL repository'ler, dosya depolama, EXIF temizleme, migration, Docker, canlı ortam

| Kurallar | Detay |
|----------|-------|
| **`infrastructure` paketine yazarsın** | `campus_domain` ve `campus_application`'ı import edersin (arayüzleri uygulamak için); `campus_contracts`'ı ve HTTP katmanını değil (AGENTS.md). |
| **`dart:io` serbest** | Sadece infrastructure paketinde. Domain, application ve contracts'ta yasak. |
| **SQL parametreli** | `$1`, `$2` ile yaz. String interpolation **yasak**. |
| **Migration elle** | `db/migrations/V{N}__<ad>.sql` sıralı (bugün V1-V5). ORM yok. |
| **Hüseyin Emre ile pair** | `ReportRepository` arayüzü application'da → sen uygularsın. Rule 02 SQL'si kritik. |
| **Dosya depolama** | `LocalFileStorage` (`packages/infrastructure/lib/src/storage/`); application'da ayrı bir arayüzü yok. |
| **Issue'larındaki işler** | Repository ve Rule 02 SQL (#17), dosya depolama (#18), bina filtresi (#160), fotoğraf sunumu (#166), canlı ortam (#167), ADR güncellemesi (#229), bozuk yükleme (#231); açıktı: Rule 06 (#164), web'i aynı adresten sunma (#221) — ikisi de kapandı (22 Aralık kontrolü). |

---

### 🟢 Çağdaş Kemal Ağca (@Cagdas3307) - Backend API / Server
**Sahip olduğu yollar (CODEOWNERS):** `packages/server`
**Sorumluluk:** Shelf endpoint'ler, auth (JWT), hata eşleme, middleware, OpenAPI, C# istatistik servisi

| Kurallar | Detay |
|----------|-------|
| **`server` paketine yazarsın** | Tüm paketleri import edebilirsin (composition root). |
| **İş kuralı yazmazsın** | Kural `domain`/`application`dadır. Sen sadece HTTP'e çevirirsin. |
| **Hata eşleme `switch` ile** | `AppError` sealed class → HTTP status, `default` dalı yok. Yeni hata eklenince derleyici uyarır. |
| **Auth middleware** | JWT doğrulama, rol koruması (`Role.student` / `Role.staff`), yenileme belirteci rotasyonu (`AuthService`). |
| **JSON ve sözleşme** | JSON elle `fromJson`/`toJson`. `campus_contracts` DTO'ları sunucuya bağlı: `report_mapper.dart` DTO'ları kullanıyor (PR #388, 21 Aralık; [ADR-09](../adr/09-campus-contracts-teslim-sonrasi.md) kararı tarihseldir); sözleşmenin kaynağı `packages/server/openapi.yaml` ve `openapi_test.dart`. |
| **Rate limit / güvenlik başlıkları** | Senin sorumluluğun (`packages/server/lib/src/middleware/`). |
| **Issue'larındaki işler** | Auth (#19), bildirim uçları (#20), detay ucu ve durum geçmişi (#159, #165), rapor uçları (#163), C# servisi ve CI'ı (#92, #168, #250), web'de görevli üstlen/çöz (#177), SIGTERM (#212), `openapi.yaml` (#220), JSON 404 (#230); açıktı: Sonar bulguları (#182), 07/11 dokümanları (#297) — ikisi de kapandı (22 Aralık kontrolü). |

---

### 🟡 Yusuf Ekenel (@yusufekenel) - Flutter Mobil (Android)
**Sahip olduğu yollar (CODEOWNERS):** `packages/app/lib/mobil/`, `packages/app/lib/ortak/` (Müberra ile)
**Sorumluluk:** Öğrenci ve görevli mobil ekranları, API istemcisi, cihazda deneme, APK

| Kurallar | Detay |
|----------|-------|
| **`app` paketine yazarsın** | Domain, application ve infrastructure import **yasak** (mimari test). `campus_contracts` bağımlılık olarak izinli ve kullanılıyor: `report_json.dart` DTO'ları okuyor (PR #388, 21 Aralık; [ADR-09](../adr/09-campus-contracts-teslim-sonrasi.md) kararı tarihseldir). |
| **İş kuralı ekranda yazma** | Validation server'da. Client sadece UX için basit kontrol. |
| **Ortak kod** | İki platformun paylaştığı kod `lib/ortak/` altında (Müberra ile ortak sahiplik); yalnız mobil kod `lib/mobil/` (ör. `lib/mobil/shared/photo/photo_picker.dart`). Copy-paste yok. |
| **State management** | `ChangeNotifier` + `ListenableBuilder`. Riverpod/Bloc **yok**. |
| **JSON elle** | `fromJson`/`toJson` elle yaz. `json_serializable` **yok**. |
| **Platform kanalları** | Kamera, konum, güvenli saklama Flutter eklentileriyle (`image_picker`, `geolocator`, `flutter_secure_storage`). Native kod yazma. |
| **Issue'larındaki işler** | Liste/oluşturma (#21), giriş (#77), görevli listesi (#78), çözüldü bildirimleri (#79), uygulama kabuğu ve API istemcisi (#170), öğrenci HTTP kaynakları (#171), cihaz turu 1 (#238); açıktı: #172 (Müberra ile), #173, #174, #268-#271, #307, #320 — 22 Aralık kontrolünde hepsi kapandı. |

---

### 🟣 Fatma Müberra Yener (@muberrayener) - Python Servisi / Test & QA
**Sahip olduğu yollar (CODEOWNERS):** `packages/app/lib/web/`, `packages/app/web/` (dondurulmuş Flutter Web, [ADR-04](../adr/04-cok-dilli-web-ve-servisler.md)), `packages/app/lib/ortak/` (Yusuf ile)
**Sorumluluk:** Python rapor servisi, contracts DTO'ları, Flutter Web responsive liste (dondurulmuş)

| Kurallar | Detay |
|----------|-------|
| **Python servisi** | `services/python-report-service`; testler `pytest -q`. Python PR'larını o inceler ([görev adımları](gorev-adimlari.md) B bölümü). |
| **Responsive düzen** | Mobile (<600px), Tablet (600-900px), Desktop (>900px): `lib/ortak/responsive/` içinde `LayoutBuilder` ile. Flutter Web'in yerini HTML/JS istemcisi aldı; `lib/web/` dondurulmuş, silinmesi (#222) teslim sonrasına ertelendi. |
| **Ortak kod** | Yusuf ile **aynı dosyaları** kullanırsınız (copy-paste yok). |
| **Issue'larındaki işler** | Responsive liste ve widget testi (#22), Python servisi (#91, #169), contracts DTO'ları (#94), Python 8001 portu (#213); açıktı: #172 (Yusuf ile), web detay ve fotoğraflar (#178), mobil bildirim rozeti (#219), web JS kapsamı (#299) — 22 Aralık kontrolünde hepsi kapandı. |

---

### 🟠 Emir Kerem Çakıcı (@KeremC23) - Esnek Destek / Test & Kalite
**Alan:** `test/e2e`, kabul testleri, dokümantasyon, yardımcı geliştirme
**Sorumluluk:** Kabul testleri yeşile çevirme, entegrasyon/E2E test, hata takibi, dokümantasyon

| Kurallar | Detay |
|----------|-------|
| **Esnek rol** | Takıma göre değişir; sunucu, infrastructure, web ve Python servisinde küçük düzeltmeler de yaptı (#210, #211, #232). |
| **Test odaklı** | Görev testlerini önce kırmızı yazıp kodla yeşile çevirmek **önceliğin**. E2E: sunucu ve PostgreSQL açıkken `E2E_ZORUNLU=1 pytest test/e2e -v`. |
| **Testi gevşetmezsin** | Kırmızı testi yeşile çevirmek için testi değil kodu değiştirirsin; testin değişmesi gerekiyorsa issue'da konuşulur. |
| **Pair programming zorunlu** | Anlamadığın her yerde Hüseyin Emre / Ertuğrul / Çağdaş ile 1-2 saat pair. |
| **30 dakika kuralı senden başlar** | Takılma → issue'a yaz → pair iste. |
| **Issue'larındaki işler** | Kabul testleri (#23), E2E (#93, #180), giriş sınırı (#210), paralel DB testleri (#211), README yapay zeka kayıtları (#226), güvenlik sertleştirmeleri (#232), seed geçmişi (#233); açıktı: demo senaryosu (#181), doküman tutarlılığı (#298) — ikisi de kapandı (22 Aralık kontrolü). |

---

### ⚪ Murat Yaman (@yamanmurat761) - Web İstemcisi
**Alan:** `web/` (HTML/CSS/JS istemcisi; CODEOWNERS'ta sahibi Murat, yedek Hüseyin Emre), SQL incelemesi
**Sorumluluk:** Ayrı web istemcisi (çekirdeğin REST API'sini tüketir), filtre/sayfalama, SQL inceleme, README mimari bölümü

| Kurallar | Detay |
|----------|-------|
| **Web testleri** | `web/tests/index.html` tarayıcıda açılır, bütün testler "pass" olmalı; CI'da "Web testleri" işi. |
| **İş kuralı yazmazsın** | Web istemcisi yalnızca API'yi çağırır; kural sunucudadır. |
| **İnceleme** | Liderin web ve doküman PR'larını o inceler ([görev adımları](gorev-adimlari.md) B bölümü). |
| **Issue'larındaki işler** | SQL incelemesi (#175), web'i gerçek sunucuya bağlama (#176), `place` için 100 karakter denetimi (#209), README mimari ve çalıştırma (#227). Web giriş ve liste (#90, atanmamış issue) PR #99 ve #128 ile Murat tarafından yapıldı. |

---

## 3. Paket Bağımlılık Matrisi (Unutma)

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

Aşağıdaki "Sahibi" sütunu `.github/CODEOWNERS`'tır: PR'ı onaylayabilecek kişiler. Başkaları da issue'sı varsa bu paketlere yazabilir (ör. Murat #209 ile `domain` ve `application`, Kerem #210 ile `server`, #211 ile `infrastructure` testleri), ama birleşme sahibin onayını bekler.

| Paket | Sahibi (onaylayan) | Import kuralı |
|-------|--------------------|---------------|
| `domain` | Hüseyin Emre, yedek Ertuğrul | Hiçbir pakete bağımlı değil; `dart:io` yok |
| `application` | Hüseyin Emre, yedek Ertuğrul | Yalnız `domain` |
| `contracts` | Hüseyin Emre, yedek Ertuğrul | Bağımlılığı yok; app ve server onu import ediyor (PR #388, 21 Aralık; ADR-09'un "bağlı değil" kararı tarihseldir) |
| `infrastructure` | Ertuğrul, yedek Hüseyin Emre | `domain`, `application` |
| `server` | Çağdaş, yedek Hüseyin Emre | Hepsi |
| `app` | `lib/mobil/` Yusuf, `lib/web/` Müberra, `lib/ortak/` ikisi; yedek Hüseyin Emre | Yalnız `contracts` ve onaylı Flutter paketleri |

---

## 4. Git / Branch / PR Şablonu

### Branch Adı
```
feature/<issue-no>-<kisa-ad>     # Yeni özellik
fix/<issue-no>-<kisa-ad>         # Hata düzeltme
test/<issue-no>-<kisa-ad>        # Test ekleme
docs/<issue-no>-<kisa-ad>        # Dokümantasyon
chore/<issue-no>-<kisa-ad>       # Ayar, bağımlılık
```

`scripts/gorev-kontrol.sh` dal adını bu kalıpla denetler; `hafta05-` gibi issue numarasız ad hata verir.

### Commit Mesajı
```
test: rule02 kabul testi kırmızı (#16)
feat: uygulama usecase'leri create, assign, resolve, list eklendi (#15)
fix: report repository race condition sql düzeltildi (#17)
docs: api tasarımı güncellendi (#220)
refactor: file storage interface ayrıldı (#18)
chore: ci workflow guncellendi (#250)
```

Önekler: `feat`, `fix`, `test`, `docs`, `refactor`, `chore`. PR başlığı da aynı biçimde ve sonunda `(#<issue-no>)`; repo squash-only olduğu için başlık `main`'deki commit mesajı olur.

### PR Açıklaması (Şablon - `.github/pull_request_template.md`)
1. **Ne yaptım** (2-3 cümle, `Closes #<no>` ya da `Refs #<no>`)
2. **Nasıl test ettim** (komutlar, ekran görüntüsü)
3. **Yapay zeka kullanımı** (araç ve model, neden, skill, ne sordum, neyi değiştirdim, token, neyi anlamadım, geliştirme ortamı, araç sürümleri)
4. **Doküman** (hangi dosya güncellendi / gerekmedi)
5. **Kontrol** (sadece issue dosyaları, sır yok, anlatabilirim)
6. **Adım kanıtı** (görev adımlarının her birinin commit hash'i, komut çıktısı ya da bağlantısı)

---

## 5. Haftalık İş Akışı

1 Kasım 2026'da eski günlük akış (Pazartesi planlama, Perşembe PR, Pazar kapanış) kaldırıldı ([Kalan işler planı](../planlar/2026-11-01-kalan-isler.md)). 24 Kasım'dan beri geçerli ritim [görev adımlarındadır](gorev-adimlari.md):

| Ne | Ne zaman |
|----|----------|
| En az bir PR'ın birleşmiş olması | Her hafta Pazar 23:59'a kadar, her üye |
| PR'ı açmak | En geç Cuma; inceleme ve düzeltme için iki gün kalsın |
| Ders (1 dk/kişi: ne birleşti, ne bloklandı) | Cuma |
| Son teslim | 23 Aralık 2026 00:00 ([teslim planı](../planlar/2026-11-24-teslim-plani.md)) |

---

## 6. Onay

Bu kuralları okudum, anladım ve uygulayacağım.

| Üye | GitHub | Onay (Issue yorumunda "okudum" yaz) |
|-----|--------|--------------------------------------|
| Hüseyin Emre | @HuseyinEmreTech | ⬜ |
| Ertuğrul Pekdemir | @ertrlpkdmr | ⬜ |
| Çağdaş Kemal Ağca | @Cagdas3307 | ⬜ |
| Yusuf Ekenel | @yusufekenel | ⬜ |
| Fatma Müberra Yener | @muberrayener | ⬜ |
| Emir Kerem Çakıcı | @KeremC23 | ⬜ |
| Murat Yaman | @yamanmurat761 | ⬜ |

---

**Not:** Bu kurallar proje boyunca geçerlidir. Değişiklik önerisi için issue aç, takım onayı al, sonra güncelle.
