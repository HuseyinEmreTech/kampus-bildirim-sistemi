---
title: "ADR-04: Çok Dilli Yüzeyler (Web, Python ve C# Servisleri)"
durum: Kabul edildi
son-guncelleme: 2026-12-12
---

# ADR-04: Çok Dilli Yüzeyler (Web, Python ve C# Servisleri)

← [ADR şablonu](00-adr-template.md) · [ADR-03](03-katmanli-mimari-ve-tek-dil.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi ve uygulandı (11 Aralık 2026 güncellemesi).** C# istatistik servisi (`services/rapor-istatistik/`), Python rapor servisi (`services/python-report-service/`) ve HTML/JS web istemcisi (`web/`) `main`'de. Hocanın beklentisinin "deneme" mi "zorunlu çok dilli ürün" mü olduğu kayıtlarda netleşmedi (doğrulanmadı).

## Bağlam

- ADR-03 tek dilli ürünü (Dart/Flutter + Dart/Shelf) ve çok dilli katkının yalnızca **ürün dışı araçlarda** olmasını seçmişti.
- Hoca, öğrencilerin **farklı bir mimaride nerede zorlandığını görmek** istiyor; ders notlarında dili serbest bırakıyor ("hâkim olduğunla git").
- Ekip 7 kişiye çıktı ve dil tercihleri dağınık:
  - Dart: Yusuf, Hüseyin, Çağdaş, Ertuğrul
  - C#: Murat, Hüseyin, Müberra, Çağdaş
  - Python: Müberra, Çağdaş
  - HTML/CSS: Murat
- Herkesin yalnızca Dart öğrenmeye zorlanması motivasyonu ve katkıyı düşürüyor; hocanın görmek istediği "mimari deneyimi" de oluşmuyor.
- Mevcut Dart çekirdeği çalışıyor: veri katmanı, auth, JWT, dosya/EXIF, migration'lar, CI ve testler.

## Seçenekler

| Seçenek | Değerlendirme |
| --- | --- |
| ADR-03'te kalmak (tek dil) | En düşük risk, ama hocanın istediği mimari deneyimi ve ekip dil tercihi karşılanmaz. |
| Tüm ürünü Python'a taşımak | Çalışan Dart sunucusu, JWT, depolar, CI çöpe gider; 15 haftada yetişmez. Reddedildi. |
| Tam mikroservis (7 servis) | Dağıtık transaction, servis keşfi, çoklu CI/deploy; ders projesi için aşırı. Reddedildi. |
| **Çekirdek + sınırlı çok dilli yüzeyler (bu ADR)** | Öğrenme hedefini karşılar, risk sınırlı. Seçildi. |

## Karar

**Çekirdek sabit, kenarlar çok dilli.**

1. **Çekirdek ürün Dart'ta kalır:** Dart/Shelf + PostgreSQL; raporlar, auth, dosya, transaction gerektiren tüm işler (Rule 04).
2. **Web istemcisi ayrı ve HTML/CSS/JS** olur; çekirdeğin REST API'sini tüketir. (Murat)
3. **Python servisi** eklenir: bildirim/rapor dışa aktarma gibi **tek yönlü** işler (FastAPI). (Müberra)
4. **C# servisi** eklenir: rapor dışa aktarma/istatistik gibi **okuma ağırlıklı** işler (.NET). (Çağdaş)
5. **Mobil** Flutter/Dart kalır. (Yusuf)
6. **Veri katmanı** Dart + PostgreSQL'de kalır. (Ertuğrul)
7. **QA/E2E** Python/araçlarla yapılır. (Kerem)
8. **Sözleşme:** İstemciler ve Python servisi çekirdekle `05-api-design.md`'deki HTTP + JSON API üzerinden konuşur. **İstisna:** C# istatistik servisi sayıları PostgreSQL'den doğrudan okur (yalnızca `SELECT`, `StatsSource.cs`); veritabanına yazmaz. Bunun bedeli, `reports` tablosunun şeması değişirse C# sorgularının da güncellenmesi gerekmesidir.

### Sınır ilkeleri

- **Transaction gerektiren işler çekirdekte kalır.** Bildirim + durum geçmişi + çözüm aynı işlemde yazılmaya devam eder (Rule 04). Bu yüzden dağıtık transaction yok.
- Yeni servisler **tek yönlü** veya **salt okunur**; çekirdeğin veritabanına yazmaz.
- Her yeni servis kendi Docker imajı, health check'i ve CI işiyle gelir; entegrasyonu Hüseyin yürütür.
- **Auth Dart'ta kalır.** Çalışan JWT akışını C#'a taşımak gereksiz risk; C# servisi auth'a bağımlı olacaksa çekirdeğin token doğrulamasını kullanır.

## Neden bu değişiklik? (hocaya özet)

- **Öğrenme hedefi:** Hocanın istediği "farklı mimariyi deneyip zorlandığımız yeri görme" ancak gerçek bir çok dilli yüzeyle olur.
- **Ekip uyumu:** Herkes kendi güçlü olduğu dilde çalışır; 7 kişilik ekipte motivasyon ve katkı artar.
- **Düşük risk:** Çalışan Dart çekirdeği ve veritabanı korunur; değişiklik kenarlarda ve yeni servislerde olur. Geri dönüş kolaydır (servisi kapat, çekirdek çalışmaya devam eder).
- **Hocanın değerlendirme kriterleri:** README'de mimari, zorluklar ve çözümler isteniyor; bu ADR ve servis bazlı notlar tam olarak bunu belgeler.

## Sonuçlar

### Avantajlar

- Hocanın görmek istediği mimari deneyimi ve "nerede zorlandık" kaydı oluşur.
- Herkes kendi dilinde çalışır; 7 kişilik ekipte iş bölümü kolaylaşır.
- Çekirdek ve veri bütünlüğü korunur.

### Değiş tokuşlar

| Risk | Önlem |
| --- | --- |
| Servisler arası tutarsızlık | Transaction gerektiren iş yok; servisler tek yönlü/salt okunur |
| Çoklu deploy/CI yükü | Her servis Docker + health check; Hüseyin entegrasyon sahibi |
| Auth'un dağılması | Auth Dart çekirdekte kalır |
| Süre yetmemesi | Python/C# servisleri "olursa" kapsamında; süre sıkışırsa kapatılır, çekirdek teslim edilir |
| Kapsamın dağılması | Öncelik sırası korunur (10-ekip bölüm 3) |

## Açık sorular

- Hoca mikroservisi **zorunlu** mu tutuyor, yoksa "deneyin" mi diyor?
- Python/C# servisleri teslim kapsamında mı, yoksa deneme/retrospektif mi?
- ~~Web istemcisi Flutter Web'in yerini mi alacak, yoksa yanında mı duracak?~~ Karar: HTML/JS istemcisi (`web/`) Flutter Web'in yerini alır. `packages/app/lib/web/` dondurulmuştur ve hâlâ repoda durur; silinmesi (#222) teslim sonrasına ertelendi (10 Aralık son hafta planı, #236).

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-10-21 | İlk taslak. ADR-03'ün yerini kısmen alır; çekirdek Dart, kenarlar çok dilli. |
| 2026-11-01 | Web yüzeyi önerisi: HTML/JS istemcisi Flutter Web'in yerini alır; `lib/web/` dondurulur. |
| 2026-12-11 | Durum: Kabul edildi; 8. madde C# servisinin veritabanını okuduğu gerçeğine göre düzeltildi; Flutter Web notu eklendi (#229) |
| 2026-12-12 | Bölümler şablon sırasına getirildi: "Alternatifler" → "Seçenekler" (Karar'dan önce), "Riskler ve önlemler" → "Değiş tokuşlar" (#229, #300) |
