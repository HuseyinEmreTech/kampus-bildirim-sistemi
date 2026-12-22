---
title: Bordo Takım - Görev Dağılımı ve Rol Tanımları
durum: Taslak
son-guncelleme: 2026-12-22
---

# Bordo Takım - Görev Dağılımı ve Rol Tanımları

← [İndeks](../00-index.md)

> **1 Kasım 2026:** Bu dağılım ilk plandır. Güncel görevler: [Kalan işler planı](../planlar/2026-11-01-kalan-isler.md).
>
> **12 Aralık 2026:** Üyeler, roller, sahiplik ve gerçekleşen görevler bugünkü `.github/CODEOWNERS` dosyasına ve issue'lara göre güncellendi. İlk planın haftalık tablosu (eski 3. bölüm) gerçekleşmediği için çıkarıldı; git geçmişinde durur.
>
> **22 Aralık 2026:** Bu dosya 12 Aralık 2026 anlık görüntüsü olarak tutulur; 3. bölümdeki issue listeleri ve PR sayıları tarihseldir. Güncel sayılar [katkı raporunda](katki-raporu.md), güncel atama ilgili issue'dadır. Onay tablosu boş olduğu için durum Taslak'tır.

Bu doküman 7 kişilik Bordo Takımı için proje rollerini, sorumlulukları ve görev dağılımını tanımlar. Hoca ekibi 6 kişi olarak dağıttı; Murat Yaman sonradan eklendi (ekip 6 → 7, PR #95).

## 1. Takım Üyeleri ve Beceriler

| Üye | GitHub | Üniversite | Bölüm | Sınıf | Beceri Seti | Ana Teknoloji |
|-----|--------|------------|-------|-------|-------------|---------------|
| **Hüseyin Emre** | `HuseyinEmreTech` | I.S.T.E | Yönetim Bilişim Sistemleri | 4 | Dart, C#, PostgreSQL, Firebase | **Tech Lead / Full Stack** |
| **Yusuf Ekenel** | `yusufekenel` | I.S.T.E | Yönetim Bilişim Sistemleri | 4 | Dart, PostgreSQL | **Flutter Mobil (Android)** |
| **Ertuğrul Pekdemir** | `ertrlpkdmr` | I.S.T.E | Yönetim Bilişim Sistemleri | 4 | Dart, PostgreSQL | **Backend / Infrastructure** |
| **Çağdaş Kemal Ağca** | `Cagdas3307` | I.S.T.E | Yönetim Bilişim Sistemleri | 4 | C#, Dart, Python, SQL, Firebase | **Backend API / C# servisi** |
| **Fatma Müberra Yener** | `muberrayener` | I.M.U | Bilgisayar Mühendisliği | 4 | Python, C#, Java, MongoDB, PostgreSQL | **Python servisi / Test & QA** |
| **Emir Kerem Çakıcı** | `KeremC23` | I.M.U | Bilgisayar Mühendisliği | 4 | Doğrulanmadı | **Destek / Test & Kalite** |
| **Murat Yaman** | `yamanmurat761` | Doğrulanmadı | Doğrulanmadı | Doğrulanmadı | C++, C#, HTML, MariaDB ([plan dosyası](yamanmurat.md)) | **Web İstemcisi (HTML/JS)** |

## 2. Roller ve Sorumluluk Matrisi

### 2.1 Temel Roller (Proje Mimarisine Göre)

Sorumlu ve yedek `.github/CODEOWNERS` dosyasındaki sahiplerdir; o yolda birleşme bu kişilerden birinin onayını ister.

| Paket/Katman | Sorumlu | Yedek | Açıklama |
|--------------|---------|-------|----------|
| `campus_domain` | **Hüseyin Emre** | Ertuğrul | Domain entities, value objects, kurallar (Rule 00-07) |
| `campus_application` | **Hüseyin Emre** | Ertuğrul | Use case'ler, servisler, repository arayüzleri |
| `campus_contracts` | **Hüseyin Emre** | Ertuğrul | DTO'lar (#94, Müberra); app ve server DTO'lara bağlı (PR #388, 21 Aralık; [ADR-09](../adr/09-campus-contracts-teslim-sonrasi.md) kararı tarihseldir) |
| `campus_infrastructure`, `db/`, `compose.yaml` | **Ertuğrul** | Hüseyin Emre | PostgreSQL repository'leri, dosya depolama, migration |
| `campus_server` | **Çağdaş** | Hüseyin Emre | Shelf router, endpoint'ler, auth middleware, hata eşleme, `openapi.yaml` |
| `campus_app` `lib/mobil/` | **Yusuf** | Hüseyin Emre | Android mobil uygulama |
| `campus_app` `packages/app/lib/web/`, `packages/app/web/` | **Müberra** | Hüseyin Emre | Dondurulmuş Flutter Web ([ADR-04](../adr/04-cok-dilli-web-ve-servisler.md)) |
| `campus_app` `lib/ortak/` | **Yusuf, Müberra** | Hüseyin Emre | İki platformun paylaştığı kod |
| Kökteki `web/` (HTML/JS istemcisi) | **Murat** | Hüseyin Emre | Ayrı web istemcisi |
| `services/python-report-service` | **Müberra** | Hüseyin Emre | Python rapor servisi (FastAPI) |
| `services/rapor-istatistik` | **Çağdaş** | Hüseyin Emre | C# istatistik servisi |
| `test/e2e` | **Kerem** (`/test/` sahibi Hüseyin Emre, yedek Ertuğrul) | - | Uçtan uca testler |

### 2.2 Çapraz Kesit Sorumluluklar

Parantez içindeki numaralar o kişiye atanmış issue'lardır.

| Alan | Sorumlu | Destek |
|------|---------|--------|
| **Teknik Liderlik / Mimari Kararlar** | Hüseyin Emre | Tüm takım |
| **CI/CD Pipeline & GitHub Actions** | Hüseyin Emre (#6, #300) | Çağdaş (#250), Kerem (#180) |
| **Veritabanı Şeması & Migration** | Ertuğrul (#17, #187, #189) | Murat, SQL incelemesi (#175) |
| **Kabul ve E2E testleri** | Hüseyin Emre, kabul testleri (#16) | Kerem: yeşile çevirme ve E2E (#23, #93, #180) |
| **SonarQube Cloud & Kalite** | Hüseyin Emre | Çağdaş (#182, #250), Müberra (#299) |
| **Dokümantasyon (ADR, README, API Docs)** | Hüseyin Emre (#183) | Ertuğrul ADR'ler (#229), Kerem README yapay zeka (#226), Murat README mimari (#227), Çağdaş `openapi.yaml` (#220) |
| **Web İstemcisi (HTML/JS)** | Murat (#176) | Çağdaş görevli işlemleri (#177), Müberra detay (#178, açık) |
| **Python servisi** | Müberra (#91, #169, #213) | - |
| **C# istatistik servisi** | Çağdaş (#92, #168) | - |
| **Deploy / VPS / HTTPS** | Ertuğrul (#167; açık: #221) | Hüseyin Emre (#295) |
| **Günlük Raporlar & Haftalık İlerleme** | Herkes kendi klasörüne | Hüseyin Emre (derleme, #228) |

## 3. Gerçekleşen Görevler (Issue'lara Göre)

Kaynak: `gh issue list --state all --limit 400 --json number,title,assignees,state,stateReason` (12 Aralık 2026). "Tamamlandı" yalnızca `COMPLETED` ile kapanan issue'lardır; "planlanmadı" (`NOT_PLANNED`) diye kapananlar ayrı sütunda. PR sayısı `gh pr list --state merged --limit 500 --json number,author` çıktısında yazara göre sayıldı.

| Üye | Tamamlandı | Açık | Planlanmadı / ertelendi | Birleşmiş PR |
|-----|------------|------|-------------------------|--------------|
| Hüseyin Emre | #6, #7, #15, #16, #228, #234, #243, #295, #301, #304 | #183, #224, #236, #249, #300, #325 | - | 57 |
| Ertuğrul Pekdemir | #17, #18, #160, #166, #167, #187, #189, #229, #231 | #164, #221 | #188 | 50 |
| Yusuf Ekenel | #21, #77, #78, #79, #170, #171, #238 | #172, #173, #174, #268, #269, #270, #271, #307, #320 | - | 40 |
| Çağdaş Kemal Ağca | #19, #20, #92, #159, #163, #165, #168, #177, #212, #220, #230, #250 | #182, #297 | - | 39 |
| Emir Kerem Çakıcı | #23, #93, #180, #210, #211, #226, #232, #233 | #181, #298 | - | 9 |
| Murat Yaman | #175, #176, #209, #227 | - | #179, #222, #223 | 6 |
| Fatma Müberra Yener | #22, #91, #94, #169, #213 | #172, #178, #219, #299 | #225 | 5 |

Atanmamış kapanan issue'lar: #2-#5, #8-#12 (hafta 3-4 kurulum işleri), #37, #45, #90. Bunlardan #90'ı (web giriş ve liste) Murat PR #99 ve #128 ile, #37'yi (app klasör taşıma) Yusuf PR #42 ile, #8 ve #9'u Ertuğrul PR #25, #30 ile yaptı. #172 iki kişiye (Yusuf, Müberra) atanmış.

## 4. GitHub Repository Yapısı ve Branch Stratejisi

### 4.1 Ana Repository
```
kampus-bildirim-sistemi/           ← Monorepo (Dart workspace)
├── packages/
│   ├── domain/          → Hüseyin Emre (owner)
│   ├── application/     → Hüseyin Emre (owner)
│   ├── contracts/       → Hüseyin Emre (owner)
│   ├── infrastructure/  → Ertuğrul (owner)
│   ├── server/          → Çağdaş (owner)
│   └── app/             → Yusuf (lib/mobil), Müberra (lib/web, dondurulmuş), ikisi (lib/ortak)
├── web/                 → Murat (HTML/JS istemcisi)
├── services/
│   ├── python-report-service/ → Müberra
│   └── rapor-istatistik/      → Çağdaş (C#)
├── db/                  → Ertuğrul (migration'lar)
├── test/                → Hüseyin Emre (owner); test/e2e Kerem
├── proje-bilgileri/     → Hüseyin Emre (derleme), herkes kendi PR'ı
└── .github/             → Hüseyin Emre (CI, templates), yedek Ertuğrul
```

### 4.2 Branch İsimlendirme
```
feature/<issue-no>-<kisa-ad>    ← Yeni özellik
fix/<issue-no>-<kisa-ad>        ← Hata düzeltme
docs/<issue-no>-<kisa-ad>       ← Dokümantasyon
test/<issue-no>-<kisa-ad>       ← Test ekleme
chore/<issue-no>-<kisa-ad>      ← Ayar, bağımlılık
```

`scripts/gorev-kontrol.sh` yalnızca bu beş öneki kabul eder; `refactor:` commit öneki olarak kullanılır, dal öneki olarak değil.

### 4.3 CODEOWNERS

Geçerli dosya: `.github/CODEOWNERS`. Tek sahipli alanlarda yazar kendi PR'ını onaylayamadığı için her alana ikinci (yedek) sahip eklendi: domain, application, contracts, `test/` ve `.github/` için Ertuğrul; infrastructure, server, app, `db/` ve `compose.yaml` için Hüseyin Emre. `web/` (Murat), `services/python-report-service` (Müberra) ve `services/rapor-istatistik` (Çağdaş) için yedek Hüseyin Emre.

## 5. Issue ve Milestone Şablonları

### 5.1 Issue Türleri ve Etiketler
| Etiket | Açıklama | Örnek |
|--------|----------|-------|
| `domain` | Domain katmanı | Rule 02 implementasyonu |
| `application` | Use case / servis | ReportCreateUseCase |
| `contracts` | API sözleşmesi | ReportDTO, pagination |
| `infrastructure` | DB, dosya, harici servis | ReportRepositoryImpl |
| `server` | Endpoint, auth, middleware | POST /reports |
| `app:mobile` | Flutter Android | Bildirim oluşturma ekranı |
| `app:web` | Web | Giriş sayfası responsive |
| `ci` | Pipeline, workflow | SonarQube entegrasyonu |
| `docs` | ADR, README, API doc | ADR-03: Fotoğraf depolama |
| `test` | Test ekleme/iyileştirme | Yarış durumu testi |

### 5.2 Öncelik Etiketleri
- `sart` → **Şart** (MVP için zorunlu)
- `olmali` → **Olmalı** (kalite/UX için önemli)
- `olursa` → **Olursa** (zaman kalırsa)
- `teslim-sonrasi` → teslimden sonraya bırakılan iş

## 6. Kişisel GitHub Planları (Her Üye Kendi Dosyasına Yazar)

Her üye `proje-bilgileri/ekip/` altındaki kendi dosyasında planını tutar:

```
proje-bilgileri/ekip/
├── huseyinemretech.md    ← Hüseyin Emre
├── yusufekenel.md        ← Yusuf Ekenel
├── ertrlpkdmr.md         ← Ertuğrul Pekdemir
├── cagdas3307.md         ← Çağdaş Kemal Ağca
├── muberrayener.md       ← Fatma Müberra Yener
├── emirkerem.md          ← Emir Kerem Çakıcı (GitHub: KeremC23)
└── yamanmurat.md         ← Murat Yaman (GitHub: yamanmurat761)
```

## 7. İletişim ve Koordinasyon

1 Kasım'da Pazartesi planlaması ve haftalık son tarihler kaldırıldı ([Kalan işler planı](../planlar/2026-11-01-kalan-isler.md)); 24 Kasım'dan beri ritim [görev adımlarındadır](gorev-adimlari.md).

| Toplantı | Sıklık | Katılımcılar | Süre |
|----------|--------|--------------|------|
| **Ders İlerleme** | Cuma | Tüm takım | 1 dk/kişi |
| **Günlük Senkron** | Günlük (async) | İlgili alt takım | GitHub Issue/PR yorumları |
| **Pair Programming** | Gerektiğinde | 2 kişi | 1-2 saat |

## 8. Riskler ve Azaltma

| Risk | Etki | Azaltma Stratejisi |
|------|------|-------------------|
| Flutter Web deneyimi az | Web gecikebilir | Flutter Web donduruldu, yerine HTML/JS istemcisi (`web/`) geldi ([ADR-04](../adr/04-cok-dilli-web-ve-servisler.md)) |
| Emir beceri seti belirsiz | Yük dağıtımı zor | Esnek rol: test, E2E ve küçük düzeltmeler (bkz. 3. bölüm) |
| 7 kişi koordinasyonu | Çakışma, gecikme | Küçük PR'lar, CODEOWNERS, async iletişim, [görev adımları](gorev-adimlari.md) |
| Backend (3 kişi) darboğaz | PR kuyruğu | Domain/App tek owner (Hüseyin), Infra/Server ayrı; her alanda yedek sahip |
| VPS yoksa deploy | Sunum riski | Canlı ortam #167 ile kuruldu (`compose.prod.yaml`, Caddy ile HTTPS) |

## 9. Onay ve Güncelleme

Bu doküman **Taslak** durumundadır. Takım onayı ve hoca görüşünden sonra **Onaylandı** yapılacaktır.

| Rol | İsim | Onay | Tarih |
|-----|------|------|-------|
| Tech Lead | Hüseyin Emre | ⬜ | |
| Mobil Lead | Yusuf Ekenel | ⬜ | |
| Backend/Infra | Ertuğrul Pekdemir | ⬜ | |
| Backend/API | Çağdaş Kemal Ağca | ⬜ | |
| Python/QA | Fatma Müberra Yener | ⬜ | |
| Destek | Emir Kerem Çakıcı | ⬜ | |
| Web İstemcisi | Murat Yaman | ⬜ | |
