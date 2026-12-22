---
title: "ADR-05: Web Yüzeyi HTML/JS, Flutter Web Dondurulur"
durum: Kabul edildi
son-guncelleme: 2026-12-22
---

# ADR-05: Web Yüzeyi HTML/JS, Flutter Web Dondurulur

← [ADR şablonu](00-adr-template.md) · [ADR-04](04-cok-dilli-web-ve-servisler.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi (21 Aralık 2026, lider kararı, #389).** Metin yapay zekanın yazdığı taslaktı; karar uygulamada olduğu için kabul edildi. Karar 1 Kasım 2026 planında alınmış ve uygulanmıştır ([plan](../planlar/2026-11-01-kalan-isler.md)).

## Bağlam

- `main`'de iki web istemcisi var: `packages/app/lib/web/` (Flutter Web, #74) ve `web/` (düz HTML/CSS/JS, #99).
- [ADR-04](04-cok-dilli-web-ve-servisler.md) web istemcisinin ayrı bir HTML/JS istemcisi olmasını seçmişti ama "Flutter Web'in yerini mi alacak, yanında mı duracak" sorusunu açık bırakmıştı.
- İki web istemcisini teslime yetiştirecek kapasite yok (1 Kasım planı).
- `web/` bugün giriş, bildirim listesi, durum ve kategori filtresi ve sayfalamayı içeriyor ([web/README.md](../../web/README.md)); görevlinin üstlenip çözmesi de birleşti (#286, 12 Aralık).

## Seçenekler

| Seçenek | Artı | Eksi |
| --- | --- | --- |
| A. İkisini de sürdürmek | Kapsam geniş | Yetişmez; aynı iş iki kez yapılır |
| B. Yalnızca HTML/JS (`web/`), Flutter Web dondurulur | Derleme adımı yok, tek istemci, ekipteki dil tercihine uygun | `lib/web/` kodu repoda ölü durur |
| C. Yalnızca Flutter Web | Mobil ile kod paylaşımı | HTML/JS iş çoktan başlamıştı; Flutter Web paketi ve derleme yükü |

## Karar

**B.** Web yüzeyi `web/` içindeki HTML/JS istemcisidir. `packages/app/lib/web/` dondurulur: yeni iş açılmaz. Web'de **öğrenci akışı kapsam dışıdır**; web yalnızca görevli içindir (öğrenci mobilden bildirir).

## Sonuçlar

### Avantajlar

- Tek web istemcisi; derleme adımı ve bağımlılık yok.
- ADR-04'teki açık soru kapanır.

### Değiş tokuşlar

- Dondurulmuş Flutter Web kodu teslimde repoda kalır; silinmesi (#222) 10 Aralık son hafta planında **teslim sonrasına** ertelendi. Hoca ya da Sonar bu ölü kodu sorabilir.
- Web testleri tarayıcıda koşuyor; `web/tests/coverage.mjs` LCOV üretir (`coverage/web-lcov.info`) ve `sonar-project.properties` içindeki `sonar.javascript.lcov.reportPaths=coverage/web-lcov.info` ile Sonar'a gönderilir (#299). Bu yüzden `web/js/**` kapsama dahildir.
- `CORS_ORIGINS` boşsa tarayıcıya hiçbir farklı kaynak için izin verilmez; web API'den farklı bir adresten sunulursa değer yazılmalı. Canlıda web ve API aynı adresten sunulur (#221; PR #324 12 Aralık'ta birleşti).

## Açık sorular

- Flutter Web kodunun silinmesi (#222): teslimden önce mi sonra mı? Plan: sonra.
- Web'in demoda aynı adresten sunulması (#221): #194 (11 Aralık) ve #324 (12 Aralık) birleşti.

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-12 | İlk taslak; 1 Kasım kararının kaydı (#229, #300) |
| 2026-12-21 | Durum "Önerildi"den "Kabul edildi"ye çevrildi (lider kararı, #389) |
| 2026-12-22 | Web JS kapsamı notu düzeltildi: `web/tests/coverage.mjs` LCOV üretir ve Sonar'a gönderilir (#299) |
