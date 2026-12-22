---
title: "ADR-09: campus_contracts Teslim Sonrasına Bırakıldı"
durum: Kabul edildi
son-guncelleme: 2026-12-22
---

# ADR-09: campus_contracts Teslim Sonrasına Bırakıldı

← [ADR şablonu](00-adr-template.md) · [Kod mimarisi](../11-kod-mimarisi-ve-korumalar.md) · [API tasarımı](../05-api-design.md) · [İndeks](../00-index.md)

## Durum

Kabul edildi (11 Aralık 2026, lider kararı, #301).

## Bağlam

[Kod mimarisi](../11-kod-mimarisi-ve-korumalar.md) `campus_contracts` paketini "JSON biçimi tek yerde tanımlıdır" diye anlatıyor; uygulama ve sunucu bu paketteki DTO'ları kullanacaktı. Bugünkü durum farklı:

- `packages/contracts/lib/src/dto.dart` içinde on DTO sınıfı ve testleri var (#94, PR #254, 10 Aralık).
- `packages/app` ve `packages/server` paketi `pubspec.yaml`'da bağımlılık olarak listeliyor, ama hiçbir dosya `package:campus_contracts` içe aktarmıyor (`grep -rl 'package:campus_contracts' packages/app packages/server` boş).
- Uygulama JSON'u kendi `lib/mobil/features/reports/data/report_json.dart` dosyasıyla, sunucu kendi `lib/src/mapper/report_mapper.dart` dosyasıyla çeviriyor.
- Sözleşmeyi bugün fiilen tutan yer `packages/server/openapi.yaml` ve onu sunucu davranışıyla karşılaştıran `packages/server/test/openapi_test.dart`.

Hocanın 11 Aralık taramasında "mimari uyumda ihmaller" notu çıktı; kod ile doküman bu noktada çelişiyor. Teslim adayına (20 Aralık) dokuz gün var.

## Seçenekler

| Seçenek | Ne gerektirir | Risk |
| --- | --- | --- |
| A. Uygulamayı ve sunucuyu DTO'lara bağlamak | Mobil kaynakların ve sunucu eşleyicilerinin DTO kullanacak şekilde çevrilmesi; çok dosya | Teslime yakın, açık mobil PR'larla (#278, #303) ve sunucu PR'larıyla çakışır |
| B. Paketi tutmak, bağlanmadığını açıkça kabul etmek | Bu ADR ve dokümanlardaki iddianın düzeltilmesi | Tekrarlanan JSON kodu teslimde kalır |
| C. Paketi ve bağımlılığı silmek | Paket, testleri, mimari test satırı, dokümanlar | Yapılmış ve test edilmiş işi (#94) atar; tasarımdaki katmanı kaybettirir |

## Karar

**B.** `campus_contracts` paketi ve testleri kalır; uygulama ve sunucu teslimde ona bağlanmaz. Teslime kadar API sözleşmesinin tek doğruluk kaynağı `openapi.yaml` ve `openapi_test.dart`'tır; JSON alan adları istemcide ve sunucuda bu sözleşmeye göre yazılır. Bağlama işi (A) teslim sonrasına bırakılır.

## Sonuçlar

### Avantajlar

- Kod ile doküman arasındaki çelişki kalkar; sunumda "paket neden kullanılmıyor" sorusunun yazılı cevabı olur.
- Teslime yakın, açık PR'larla çakışan büyük bir değişiklik yapılmaz.

### Değiş tokuşlar

- JSON çevirisi iki yerde (uygulama ve sunucu) ayrı yazılı kalır; bir alan adı değişirse ikisi de elle güncellenir. Bunu `openapi_test.dart` ve uç testleri kısmen yakalar.
- `campus_app` ve `campus_server` kullanılmayan bir bağımlılık taşır.

## Açık sorular

- Teslim sonrası bağlama: #305 (`teslim-sonrasi`) 21 Aralık 2026'da yapıldı; uygulama (`report_json.dart`) ve sunucu (`report_mapper.dart`) DTO'ları kullanıyor, `openapi_test.dart` DTO alanlarını şemayla karşılaştırıyor.
- `11-kod-mimarisi-ve-korumalar.md`'deki "JSON biçimi tek yerde tanımlıdır" cümlesi ve diyagramdaki `server --> contracts` oku bu karara göre düzeltildi (#297, 12 Aralık'ta kapandı).

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-11 | İlk sürüm, kabul (#301) |
| 2026-12-21 | Kararın "teslim sonrası" kısmı uygulandı: app ve server DTO'lara bağlandı (#305) |
