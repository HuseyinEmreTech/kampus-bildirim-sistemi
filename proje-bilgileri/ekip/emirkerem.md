---
title: Emir Kerem Çakıcı - Kişisel Plan
durum: Taslak
son-guncelleme: 2026-12-22
---

# Emir Kerem Çakıcı - Kişisel Plan

← [İndeks](../00-index.md)

> **Güncel durum (22 Aralık 2026):** #334 (af0dd5e) ve #343 (d98626b) main’e birleşti; birleşen PR sayısı #334 ve #343 ile artar, kesin sayı katkı raporunda `git log` ile yeniden kontrol edilir. #181 için `docs/181-demo-senaryosu-elle-kabul` dalında demo senaryosu ve USR 01–07 kabul tablosu hazırlandı; 19 Aralık’ta canlı VPS’te kısmi elle kabul turu yapıldı: 26 satırdan 25 geçti (5’i yerel yedekte HTTP ile), 1 kapsam dışı. Canlıda ikinci öğrenci ve ikinci görevli hesabı henüz elime geçmedi; Hüseyin’den bekleniyor. #299’un LCOV/Sonar kısmını Yusuf üstlendi (PR #380, 18 Aralık’ta birleşti).


**Rol:** Esnek Destek / Test & Kalite / Yardımcı Geliştirici
**Ana Sorumluluk:** Takıma göre esnek - Test yazımı, hata düzeltme, dokümantasyon, küçük feature'lar

> **Not:** GitHub kullanıcı adı `KeremC23`. Aşağıdaki haftalık plan geçmiş kayıttır; güncel atama ve öncelikler issue yorumlarıyla izlenir.
> **Önemli:** Bu rol/dağıtım öneridir. **Beğenmezsen değiştiririz** - Hüseyin Emre ile konuşup eline uygun, öğrenmek istediğin alana çeviririz (mobil, backend, web, infra, tamamen test, vs.).

## Haftalık Hedefler

### Hafta 3-4 (Geçmiş): Kurulum ve Öğrenme
- [ ] Flutter/Dart kurulum, projeyi çalıştırma
- [ ] Repository klonlama, branch oluşturma, PR açma öğrenme
- [ ] AGENTS.md, proje dokümanları okuma
- [ ] Hüseyin Emre ile pair programming (1-2 saat)

### Hafta 5 (12 - 18 Eki): **Hafta 5 - Bugün Başlangıç (12 Eki Pazartesi)**
- [ ] **Görev**: Test yazımı - Domain/Application kabul testlerini yeşile çevirme
- [ ] **Öğrenme**: `campus_domain` testleri, Rule 02/04/05 test senaryoları
- [ ] **Branch**: `test/week5-rule02-race-condition`
- [ ] **Commit planı**:
  - `test(domain): rule02 assign race condition test`
  - `test(application): rule04 resolve requires photo test`

### Hafta 6 (19 - 25 Eki): Entegrasyon Testleri
- [ ] **Görev**: Infrastructure/Server entegrasyon testleri
- [ ] Testcontainers ile PostgreSQL test DB kurulumu
- [ ] RepositoryImpl testleri (Ertuğrul ile pair)
- [ ] **Branch**: `test/week6-integration-repo`
- [ ] **Commit planı**:
  - `test(infrastructure): report repository integration tests`
  - `test(server): auth endpoint integration tests`

### Hafta 7 (26 Eki - 1 Kas): E2E ve Contract Testleri
- [ ] **Görev**: API contract testleri (Schemathesis/Pact benzeri)
- [ ] Flutter integration test'leri (Yusuf/Fatma ile)
- [ ] **Branch**: `test/week7-e2e-contract`
- [ ] **Commit planı**:
  - `test(contracts): api contract validation`
  - `test(app): e2e student report flow`

### Hafta 8 (2 - 8 Kas): Performans ve Güvenlik Testleri
- [ ] **Görev**: Load test (k6/hey), güvenlik taraması (OWASP ZAP basit)
- [ ] Rate limit test, brute force test
- [ ] **Branch**: `test/week8-perf-security`
- [ ] **Commit planı**:
  - `test(perf): load test script k6`
  - `test(security): rate limit brute force tests`

### Hafta 9 (9 - 15 Kas): 1. Sunum Desteği
- [ ] **Görev**: Demo verisi hazırlığı, sunum kayıt yardımı
- [ ] Sahte veri scriptleri (seed) genişletme
- [ ] **Branch**: `chore/week9-demo-data`
- [ ] **Commit planı**:
  - `chore: extended seed data for demo`
  - `docs: demo script`

### Hafta 10 (16 - 22 Kas): Hata Takibi ve Regression
- [ ] **Görev**: Bug triage, regression test suite genişletme
- [ ] Flaky test tespiti ve düzeltme
- [ ] **Branch**: `test/week10-regression`
- [ ] **Commit planı**:
  - `test: regression suite for reported bugs`
  - `fix: flaky test stabilization`

### Hafta 11 (23 - 29 Kas): Dokümantasyon ve Yardım
- [ ] **Görev**: API dokümantasyonu yardımı (Çağdaş ile)
- [ ] Kullanım kılavuzu ekran görüntüleri
- [ ] **Branch**: `docs/week11-api-docs-help`
- [ ] **Commit planı**:
  - `docs: api endpoint examples`
  - `docs: user guide screenshots`

### Hafta 12 (30 Kas - 6 Ara): Release Hazırlığı
- [ ] **Görev**: Release notları, changelog, APK/Web linkleri toplama
- [ ] GitHub Release oluşturma yardımı
- [ ] **Branch**: `release/week12-prep`
- [ ] **Commit planı**:
  - `chore: release notes v1.0.0`
  - `ci: release workflow`

### Hafta 13 (7 - 13 Ara): Final Test ve Sunum
- [ ] **Görev**: Smoke test suite, canlı demo rehearsal
- [ ] **Branch**: `test/week13-smoke`
- [ ] **Commit planı**:
  - `test: smoke test suite`
  - `chore: demo rehearsal checklist`

### Hafta 14 (14 - 20 Ara): Test Haftası
- [ ] Sadece kritik hata düzeltmeleri
- [ ] Takımla manuel test oturumları
- [x] #181 demo senaryosu ve USR 01–07 kabul tablosu, 19 Aralık kısmi tur: lider incelemesi uygulandı, sonuçlar işlendi; PR [#383](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/383) 19 Aralık'ta birleşti
- [x] PR #383 birleşti (19 Aralık); #181'e tek satırlık kapanış özeti yazıldı ve issue liderce 21 Aralık'ta kapandı
- [x] "Hocanın sorabileceği sorular" cevaplarını kendi cümlelerimle yaz: #204, #205 ve #206 cevaplandı (19 Aralık); PR #383'te Hüseyin soru yazmadı
- [ ] Canlıda ikinci öğrenci ve ikinci görevli hesabı gelirse 02-c, 03-c, 05-b, 06-b satırlarını canlıda ve arayüzden tekrarla (şimdi yalnız yerel yedekte HTTP ile gözlendi)
- [ ] USR 01-a satırına konum ve yöntemi ekle (gerçek GPS mi sahte konum mu; şimdi kaydedilmedi)
- [ ] Web'de yanlış parola (USR 07-b) ve haber rozetinin uygulama açıkken yenilenmesi (USR 03-a) ayrıca denenmedi; vakit varsa dene
- [x] Yedek ekran kaydını al (19 Aralık'ta alındı; kayıtlar repoya eklenmez)
- [ ] Yedek ekran kaydını baştan sona oynat; parola, e-posta ya da anahtar görünmediğini ve sesin/okunabilirliğin yeterli olduğunu kontrol et

### Hafta 15 (21 - 27 Ara): Teslim
- [ ] Canlı demo desteği (teslim 23 Aralık 00:00)
- [ ] Demo akışını sunumdan önce bir kez baştan sona prova et
- [ ] Katkı raporu: Yazılan testler, düzeltme sayısı, öğrenilenler
- [ ] Bu bilgisayardaki yerel demoyu kapat: `docker compose -p campus-demo down` (veriyi de silmek istersen `-v`); eski `campus-canli` projesine dokunma

---

## Esnek Görev Havuzu (Hafta içinde alınabilecek)

| Öncelik | Görev | Sahip | Branch Örneği |
|---------|-------|-------|---------------|
| Yüksek | Kabul testi yeşile çevir | Hüseyin Emre atar | `test/rule-XX-fix` |
| Orta | Widget test ekle | Yusuf/Fatma ister | `test/widget-XXX` |
| Orta | API contract test | Çağdaş ister | `test/contract-XXX` |
| Düşük | Dokümantasyon düzeltme | Herkes | `docs/fix-XXX` |
| Düşük | Küçük UI pürüzü | Yusuf/Fatma | `fix/ui-XXX` |

## Bağımlılıklar
- **Hüseyin Emre**: Görev atama, code review, pair programming
- **Tüm takım**: Yardım istediğinde 30 dk kuralı (AGENTS.md Madde 9)

## Raporlar

- [2026-11-15](raporlar/KeremC23/2026-11-15.md) — E2E, CI ve demo taslakları (#204, #205, #206).
- [2026-11-29](raporlar/KeremC23/2026-11-29.md) — Giriş ayarı ve paralel PostgreSQL testleri (#257, #258).
- [2026-11-30](raporlar/KeremC23/2026-11-30.md) — Eski incelemelerin düzeltmeleri, çakışma çözümü ve gerçek HTTP doğrulaması.

- [2026-12-06](raporlar/KeremC23/2026-12-06.md) — Belge ve güvenlik çalışması, 6 Aralık incelemeleri, main güncellemesi ve doğrulama.
- [2026-12-10](raporlar/KeremC23/2026-12-10.md) — Seed açılış geçmişi, dinamik port takibi ve güncel PR inceleme kayıtları.
- [2026-12-12](raporlar/KeremC23/2026-12-12.md) — Port incelemesi, belge tutarlılığı ve birleşme sonrası kapanış kayıtları.
- [2026-12-13](raporlar/KeremC23/2026-12-13.md) — Kişisel katkı raporu, Git/PR sayımı ve AI destekli revizyonların kanıtları (#224); compose/Caddy CI kontrolü ve bozuk kopya test kanıtları (#340).
- [2026-12-16](raporlar/KeremC23/2026-12-16.md) — Demo senaryosu ve USR 01–07 elle kabul tablosu taslağı, canlı VPS ve yerel yedek ortamı, geliştirme ortamı kurulumu (#181).
- [2026-12-18](raporlar/KeremC23/2026-12-18.md) — PR #383 lider incelemesi: kampüs sınırı ve yerel yedek HTTP notu düzeltildi (#181).
- [2026-12-19](raporlar/KeremC23/2026-12-19.md) — Canlı VPS'te kısmi elle kabul turu: 25 geçti (5'i yerel yedekte HTTP ile), 1 kapsam dışı (#181).
