---
title: "ADR-08: Durum Geçişi Yarışa Karşı SQL'de Atomik"
durum: Kabul edildi
son-guncelleme: 2026-12-22
---

# ADR-08: Durum Geçişi Yarışa Karşı SQL'de Atomik

← [ADR şablonu](00-adr-template.md) · [Mimari](../02-architecture-overview.md) · [Kod mimarisi](../11-kod-mimarisi-ve-korumalar.md) · [Alan tasarımı](../03-domain-design.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi (21 Aralık 2026, lider kararı, #389).** Metin yapay zekanın yazdığı taslaktı; karar uygulamada olduğu için kabul edildi.

## Bağlam

Bildirimin durumu üç adımdan geçer: `Yeni` → `Ustlenildi` → `Cozuldu` ([Rule 02, 03, 05](../03-domain-design.md)). İki görevli aynı anda aynı bildirimi üstlenmeye çalışırsa yalnızca biri kazanmalıdır (Rule 02).

Dokümanlar (`02`, `11`) kuralın `Report.assign(Actor)` gibi domain metotlarında işlendiğini anlatıyordu. Koda bakınca durum şöyle:

- Üretim kodu (use case'ler) domain'deki `Report.assign` / `Report.resolve` metotlarını **çağırmaz**. `ReportAssignUseCase` `ReportRepository.assign(...)`, `ReportResolveUseCase` `ReportRepository.resolve(...)` çağırır.
- Depo tek bir koşullu `UPDATE` çalıştırır (`report_repository_impl.dart`):
  - üstlenme: `... WHERE report_id = $1 AND assignee_id IS NULL AND status = 'Yeni'`
  - çözme: `... WHERE report_id = $1 AND assignee_id = $2 AND status = 'Ustlenildi'`
- Domain metotları üretimde çağrılmaz. Yalnızca testlerde çağrılır: domain testlerinde (`packages/domain/test/report/report_test.dart`) ve application testlerinin sahte deposunda (`packages/application/test/support/fake_report_repository.dart`). Server testlerinin sahte deposu (`packages/server/test/support/fake_report_repository.dart`) `assign`/`resolve` çağrılarında domain metodunu çağırmaz; çağrıyı kaydedip önceden ayarlanan sonucu döner (dosyadaki `assignedReport` yardımcısı yalnızca test verisi kurarken `Report.assign` kullanır).

Yani kuralın **gerçekten uygulanan** hâli SQL'dedir; domain metotları ise aynı kuralın okunabilir ifadesidir.

## Seçenekler

1. **Önce oku, domain metodunu çağır, sonra yaz.** Okuma ile yazma arasında başka işlem araya girebilir; iki görevli de "Yeni" görür, ikisi de başarılı sanır, sonuncu yazan kazanır. Kilit (`SELECT ... FOR UPDATE`) veya sürüm sütunu gerekir; bu da işlem yönetimi ve karmaşıklık ekler.
2. **Koşullu `UPDATE` (seçilen).** Koşul ve yazma tek ifadedir; PostgreSQL satırı kilitleyerek ikinci işlemin koşulu yeniden değerlendirmesini sağlar. Etkilenen satır 0 ise kaybeden bellidir.
3. **Her ikisi:** önce domain ile denetle, sonra koşullu `UPDATE`. Aynı kural iki yerde yazılır; ayrışırsa hangisinin doğru olduğu belirsizleşir.

## Karar

Rule 02 ve Rule 03'ün **yarışa karşı korunan** uygulaması koşullu `UPDATE` ile veritabanındadır (seçenek 2). Domain metotları (`Report.assign`, `Report.resolve`) kuralın belgesi ve testidir: kural ne diyor, hangi hatayı döner sorusunun örnek ve çalıştırılabilir cevabı. Üretim akışında yerlerine geçmezler.

Bu bilinçli bir sadeleştirmedir; tek kampüs ve birkaç yüz kullanıcı için ek kilit ya da sürüm sütunu gereksizdir ([proje kapsamı](../01-project-scope.md)).
AGENTS.md'deki "Durum yalnızca metotla değişir" kuralı **domain nesnesi** içindir: bellekteki `Report` değişmez, durum `assign`/`resolve` ile yeni nesne olarak üretilir. Kalıcı satır ise veritabanında koşullu `UPDATE` ile güncellenir; iki kural çelişmez, farklı şeyleri (nesne, satır) yönetir.

## Sonuçlar

### Avantajlar

- Yarış koşulu veritabanı seviyesinde kapanır; uygulama kodu kilit yönetmez.
- Tek sorgu, tek gidiş-dönüş; test edilmesi kolay (eşzamanlı üstlenme ve çözme testleri).
- Kural ihlali sonucu net: etkilenen satır 0 → hata (`409`/`InvalidTransition`/`403`).

### Değiş tokuşlar

- **Kural iki yerde yazılı:** domain metodu ve SQL koşulu. Biri değişirse diğeri unutulabilir. Bunu yakalayan, aynı senaryoları kapsayan testlerdir (domain testi ve `@Tags(['db'])` depo testleri).
- Domain metotları üretimde çalışmadığı için "domain kuralı koruyor" demek **yanlış**; doğrusu "kuralı belgeliyor ve test ediyor".
- **Sahte depolar üretimden farklı yoldan gider.** Application testlerinin sahte deposu geçişi domain metoduyla (`Report.assign`/`Report.resolve`) yapar; server testlerinin sahte deposu geçişi domain metodunu çağırmadan doğrudan sonuç döner. Üretimde ise aynı geçişi SQL yapar. Bu testler kuralın doğru yazıldığını gösterir, SQL koşulunun doğru olduğunu göstermez; onu yalnızca gerçek PostgreSQL ile çalışan depo testleri sınar.
- Hata nedeninin ayrımı (zaten üstlenilmiş mi, yok mu, yetkisiz mi) için başarısız `UPDATE`'ten sonra durum okunur; bu ikinci sorgu yarıştan etkilenmez çünkü karar zaten verilmiştir.

## Açık sorular

- Domain metotlarını ileride üretimde kullanmak (örn. yalnızca iyi niyetli ön denetim) gerekir mi? Doğrulanmadı; şimdilik gerek görülmedi.
- Eşzamanlı üstlenme ve eşzamanlı çift çözme için depo testleri var (`report_repository_impl_test.dart`: `Future.wait` ile iki çağrı). Bu testler `@Tags(['db'])` etiketlidir: ana CI akışı `-x db` ile atlar, ama `sonar.yml` ve `infrastructure-db.yml` bunları PostgreSQL 16 ile koşar. Yerelde çalıştırmak için gerçek PostgreSQL gerekir.

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-02 | İlk taslak (#229; Hüseyin Emre'nin 26 Kasım yorumu üzerine). |
| 2026-12-09 | Hüseyin Emre'nin 6 Aralık incelemesi: sahte depoların domain metodunu çağırdığı, CI'ın DB testlerini koştuğu ve AGENTS.md ilişkisi eklendi. |
| 2026-12-12 | Değişiklik geçmişi şablona uygun tablo yapıldı (#229, #300) |
| 2026-12-21 | Durum "Önerildi"den "Kabul edildi"ye çevrildi (lider kararı, #389) |
| 2026-12-22 | Sahte depolar notu düzeltildi: yalnız application sahte deposu geçişi domain metoduyla yapar; server sahte deposu `assign`/`resolve` çağrılarında domain metodunu çağırmaz |
