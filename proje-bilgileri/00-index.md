---
title: "Campus Report: Proje Dokümantasyonu"
durum: Güncel
son-guncelleme: 2026-12-22
---

# Campus Report: Proje Dokümantasyonu

← [Ana README](../README.md) · [Vault rehberi](README.md)

Kampüs sorun bildirim sistemi. Öğrenci kampüste gördüğü sorunu fotoğraf ve konumla bildirir, görevli üstlenir ve çözer, çözülünce öğrenciye sistemde haber gider.

> **Son durum (22 Aralık 2026): proje tamamlandı.** Özellikler dondu, teslim sürümü `v1.0.0`; teslim 23 Aralık 2026 00:00. Ekip sayısı ve roller [ekip tablosunda](10-ekip-ve-yol-haritasi.md#1-ekip), güncel tarihler [teslim takviminde](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257). Dil/iş dağılımı ve çok dilli yüzeyler: [ADR-04](adr/04-cok-dilli-web-ve-servisler.md).

## Buradan başla

0. Vault nasıl incelenir, kim nereden başlar: [Vault rehberi](README.md)
1. Proje ne ve neden: [Proje kapsamı ve amacı](01-project-scope.md)
2. Bu hafta ne oldu: [Haftalık kayıtlar](haftalik/00-haftalik-index.md)
3. Ekibe yeni katıldıysan: [Başlangıç rehberi](ekip/00-baslangic-rehberi.md)
4. Kim ne yapıyor: [Teslim planı](planlar/2026-11-24-teslim-plani.md), [Kalan işler planı](planlar/2026-11-01-kalan-isler.md), [Ekip ve yol haritası](10-ekip-ve-yol-haritasi.md)

## Tasarım dokümanları

| # | Doküman | Ne anlatır | Durum |
| --- | --- | --- | --- |
| 01 | [Proje kapsamı ve amacı](01-project-scope.md) | Problem, amaç, kullanıcılar, akış, kapsam, riskler | Taslak |
| 02 | [Mimari genel bakış](02-architecture-overview.md) | Teknolojiler, katmanlar, ilkeler | Güncel |
| 03 | [Domain tasarımı](03-domain-design.md) | Varlıklar, kurallar, durum akışı | Güncel |
| 04 | [Kullanıcı hikayeleri](04-user-stories.md) | USR 01-07 ve kabul ölçütleri | Taslak |
| 05 | [API tasarımı](05-api-design.md) | Endpoint'ler, örnek istek ve yanıtlar | Güncel |
| 06 | [Güvenlik ve gizlilik](06-security-and-privacy.md) | Riskler ve kararlar | Taslak |
| 07 | [Geliştirme ortamı](07-development-environment.md) | Makine, araçlar, kurulum | Güncel |
| 08 | [Geliştirme süreci](08-development-process.md) | Yöntem, feature branch akışı, kalite, test | Taslak |
| 09 | [Yapay zeka kullanımı](09-ai-usage.md) | Çalışma ilkeleri, review süresi, prompt'lar | Güncel |
| 10 | [Ekip ve yol haritası](10-ekip-ve-yol-haritasi.md) | Ekip, roller, GitHub kullanımı, 15 haftalık plan | Onaylandı; güncel ekip ve teslim takvimi |
| 11 | [Kod mimarisi ve korumalar](11-kod-mimarisi-ve-korumalar.md) | Paketler, izinli bağımlılıklar, hatayı önleyen korumalar | Onaylandı |
| 12 | [Veritabanı şeması](12-veritabani-semasi.md) | ER diyagramı 03'te; 6 tablo, ilişkiler, veritabanının denetlediği kurallar, indeksler, migration'lar | Güncel |
| - | [Görev adımları](ekip/gorev-adimlari.md) | Issue'dan birleşmeye her adım; kurulum, kanıt, kontrol betiği ve kancalar (harfiyen uygulanır) | Güncel |
| - | [E2E test ve demo rehberi](ekip/test-rehberi.md) | E2E testlerinin kurulumu ve koşulması, yerel demo ortamı, GitHub Actions'taki test işleri | Güncel |
| - | [Görev dağılımı 2026](ekip/gorev-dagilimi-2026.md) | Üyeler, roller, sahiplik; issue ve PR sayıları 12 Aralık 2026 anlık görüntüsü | Taslak (tarihsel) |
| - | [Başlangıç kuralları](ekip/BASLANGIC_KURALLARI.md) | Her üye için roller, kurallar, onay tablosu | Taslak (onay tablosu boş) |
| - | [Uygulama planı: kalan işler](planlar/2026-11-01-kalan-isler.md) | İlk kalan işler planı ve bağımlılıklar; güncel tarihler #236 teslim takviminde | Güncel |
| - | [Uygulama planı: teslime kadar](planlar/2026-11-24-teslim-plani.md) | 24 Kasım taramasında bulunan yeni işler (T1-T13), kritik yol, "bitti" tanımı, katkı dengesine göre dağılım, takvim | Güncel |
| - | [Uygulama planı: repo iskeleti](planlar/2026-10-02-repo-iskeleti.md) | Hafta 4'ün ilk işi, adım adım | Tamamlandı |
| - | [ADR-01: Dart backend ve PostgreSQL](adr/01-dart-backend-postgresql.md) | Geri dönülmesi zor karar | Kabul edildi |
| - | [ADR-02: Kod kalitesi aracı](adr/02-kalite-araci-sonarqube-cloud.md) | SonarQube Cloud ve yerel analiz kararı, karşılaştırma matrisi | Kabul edildi |
| - | [ADR-03: Katmanlı mimari ve tek dilli ürün](adr/03-katmanli-mimari-ve-tek-dil.md) | Ürün tek dil; esneklik dağıtıma girmeyen araçlarda; çok dilli ürün reddi | Yerini ADR-04 aldı |
| - | [ADR-04: Çok dilli yüzeyler](adr/04-cok-dilli-web-ve-servisler.md) | Çekirdek Dart; web HTML/JS, Python ve C# servisleri; neden ve riskler | Kabul edildi |
| - | [ADR-05: Web yüzeyi HTML/JS](adr/05-web-yuzeyi-html-js.md) | Web `web/` içinde HTML/JS; Flutter Web dondurulur; web'de öğrenci akışı kapsam dışı | Kabul edildi |
| - | [ADR-06: Demo ve canlı ortam](adr/06-demo-ve-canli-ortam.md) | VPS varsa Caddy ile HTTPS, yoksa yerel ağ demosu; demo verisi canlıya yüklenmez, hesaplar betikle açılır | Kabul edildi |
| - | [ADR-07: Yalnızca squash ve yığın PR](adr/07-squash-ve-yigin-pr.md) | `main`'e yalnızca squash; yığın PR'da retarget ve rebase kuralları | Kabul edildi |
| - | [ADR-08: Durum geçişi SQL'de atomik](adr/08-durum-gecisi-sql-atomik.md) | Rule 02/03 yarış koruması koşullu UPDATE'te; domain metotları belge ve test | Kabul edildi |
| - | [ADR-09: campus_contracts teslim sonrasına bırakıldı](adr/09-campus-contracts-teslim-sonrasi.md) | Karar tarihseldi: app ve sunucu DTO'lara #305 ile bağlandı (PR #388, 21 Aralık); sözleşmenin kaynağı `openapi.yaml` ve testi | Kabul edildi |
| - | [ADR-10: Canlıya otomatik dağıtım](adr/10-canliya-otomatik-dagitim.md) | CI yeşil bitince GitHub Actions SSH ile canlıyı günceller; anahtar sunucuda yalnız `canli-guncelle.sh`'ı çalıştırır | Kabul edildi |
| - | [ADR şablonu](adr/00-adr-template.md) | ADR yazma kuralı | Şablon |
| - | [Demo senaryosu ve elle kabul turu](ekip/demo-senaryosu.md) | Kısmi tur 19 Aralık 2026'da canlı VPS'te yapıldı: 26 satırdan 25 geçti (5'i yerel yedekte HTTP ile), 1 kapsam dışı; kalan satırlar Doğrulanmadı | Taslak |

## İzleme kayıtları

Projede olan biten her şey bu kayıtlarda tutulur.

| Kayıt | Ne tutulur |
| --- | --- |
| [Haftalık kayıtlar](haftalik/00-haftalik-index.md) | Haftanın proje kararları, teknoloji yığını değişiklikleri, gün gün yapılanlar |
| [Katkı raporu](ekip/katki-raporu.md) | Her üyenin modülleri, PR ve test sayıları, yapay zeka araçları; 3-24 Kasım boşluğunun açıklaması |
| Günlük raporlar ([Hüseyin](ekip/huseyinemretech.md#raporlar), [Ertuğrul](ekip/ertrlpkdmr.md#raporlar), [Çağdaş](ekip/cagdas3307.md#raporlar), [Yusuf](ekip/yusufekenel.md#raporlar), [Fatma](ekip/muberrayener.md#raporlar), [Emir](ekip/emirkerem.md#raporlar), [Murat](ekip/yamanmurat.md#raporlar)) | Her üyenin çalıştığı her gün: ne yaptı, ne yapamadı, ne değişti, neyi neden seçti; katkı raporunun kaynağı |
| [Teknoloji değişiklikleri](kayitlar/teknoloji-degisiklikleri.md) | Yığına giren, değişen ve elenen her şey |
| [Hata kayıtları](kayitlar/hata-kayitlari.md) | Yapay zekanın ve bizim yaptığımız hatalar, düzeltmeler, dersler |
| [SonarQube puanları](kayitlar/sonarqube-puanlari.md) | Tarama puanları ve bulgu çözüm günlüğü |
| [Skill kataloğu](kayitlar/skill-katalogu.md) | Her Skill: ne, neden var, projede neden, durum |
| [Skill, Plugin ve araç kullanım günlüğü](kayitlar/skill-ve-arac-kullanimi.md) | Haftalık: hangi Skill, nerede, neden, sonuç |
| [Yığın PR birleşme süreci](kayitlar/2026-10-17-yigin-pr-birlesme-sureci.md) | Squash-only korumada yığın (stacked) PR'ların birleşme yolu, çıkan tuzaklar ve çakışma çözümü |
| [18 Ekim 2026 - PR birleşme ve issue notları](kayitlar/2026-10-18-pr-birlesme-ve-issue-notlari.md) | Günün PR/issue özeti, kararlar ve açık sorular |
| [23 Ekim 2026 - SQL incelemesi](kayitlar/2026-10-23-sql-inceleme.md) | Migration ve sorguların ölçümlü incelemesi (50.000 bildirim): yavaş sorgu yok, gizli riskler ve öneriler |
| [25-26 Ekim 2026 - PR inceleme notları](kayitlar/2026-10-26-pr-inceleme-notlari.md) | 21 açık PR'ın inceleme sonucu, kime ne yazıldığı ve gerekçeleri |
| [1 Kasım 2026 - PR inceleme ve birleştirme turu](kayitlar/2026-11-01-pr-inceleme-ve-birlesme.md) | 40+ PR'ın tek tek incelenmesi, zincir rebase'leri, kurtarma PR'ları ve süreç önlemleri |
| [1 Kasım 2026 - Görev dağılımı ve dokümantasyon denetimi](kayitlar/2026-11-01-gorev-dagilimi-ve-dokumantasyon-denetimi.md) | Durum tespiti, kararlar, ekip genelinde dokümantasyon denetimi ve herkesten istenenler |
| [Cihazda deneme, tur 1](kayitlar/2026-12-04-cihaz-deneme-tur-1.md) | Mobil uygulamanın gerçek Android telefonda deneme tablosu (#238): 12 satırın sonuçları ve dört bulgu |
| [Cihazda deneme, tur 2](kayitlar/2026-12-12-cihaz-deneme-tur-2.md) | Canlı sunucuyla telefon denemesi (#238): 10 satır (8 geçti, 2 kaldı); PNG reddi (#333) ve seçilen fotoğraf etiketi (#271) açık |

## Dokümantasyon kuralları

Bu dokümanların güncel kalması projenin bir parçasıdır.

1. **Aynı PR'da güncelle.** Davranış değişen her PR ilgili dokümanı da değiştirir.
2. **Önce spec, sonra kod.** Kural veya hikaye değişecekse önce doküman güncellenir.
3. **Her PR bir kayıt.** PR şablonu doldurulur: ne yapıldı, test, yapay zeka kullanımı, doküman.
4. **Haftalık dosya güncel tutulur.** Kararlar ve teknoloji değişiklikleri o hafta içinde yazılır.
5. **ADR'lar silinmez.** Karar değişirse eski kaydın durumu "Yerini ADR-NN aldı" olur.
6. **Her dokümanın başında** `durum` ve `son-guncelleme` alanı bulunur.
7. **Dosya adları:** sıra numarası veya tarih + kebab-case, Türkçe karakter yok. İçerik Türkçedir.
8. **Bağlantılar** standart Markdown biçimindedir; GitHub'da ve Obsidian'da aynı çalışır.
9. **Kontrol:** doküman eklendikten sonra Obsidian CLI ile çözülemeyen bağlantılar ve yetim dosyalar taranır.

## Terimler

| Terim | Anlam |
| --- | --- |
| **Report** | Öğrencinin açtığı sorun kaydı |
| **Notification** | Öğrenciye sistemde gösterilen "çözüldü" haberi |
| **Staff** | Bildirimi üstlenip çözebilen görevli |
| **Student** | Sorun bildiren öğrenci |

## Kararlar

| Karar | Öneri | Durum |
| --- | --- | --- |
| Backend dili ve veritabanı | Dart (Shelf) ve PostgreSQL | Kabul ([ADR-01](adr/01-dart-backend-postgresql.md)) |
| Takım büyüklüğü ve süre | Güncel üye listesi ve dönem takvimi | Kabul ([ekip](10-ekip-ve-yol-haritasi.md)) |
| Konum alma | GPS; izin yoksa bina listesi | Kabul ([mimari](11-kod-mimarisi-ve-korumalar.md#5-konum)) |
| Çözümde sonuç fotoğrafı | Zorunlu | Kabul |
| Teslim tarihi | 23 Aralık 2026 00:00; erişilebilir GitHub adresi paylaşılır. Teslim adayı 20 Aralık, gönderim 22 Aralık ([teslim planı](planlar/2026-11-24-teslim-plani.md)) | Kabul (hoca duyurusu, 24 Kasım) |
| Sunum tarihleri | 2. sunum tarihi ve biçimi | Doğrulanmadı: hoca yanıtı bekleniyor |
| Kampüs sınırı koordinatları | Canlıda İskenderun geneline genişletildi (lider, 16 Aralık; bkz. [demo senaryosu](ekip/demo-senaryosu.md)); yerelde `.env.example` örneği: güneybatı 36.5840, 36.1715, kuzeydoğu 36.5900, 36.1770 | Uygulandı (canlı); kesin sınır koordinatları repoda yok, doğrulanmadı |
| `OUTSIDE_CAMPUS` HTTP durumu | `422` | Uygulandı (#164) |
| Görevlinin üstlendikleri listesi | `GET /api/reports?assignee=me` | Uygulandı; [API](05-api-design.md) |
| Fotoğraf saklama | Sunucu diski, veritabanında yol; okuma uçta yetki denetimli | Uygulandı; [fotoğraf sunumu](05-api-design.md#fotoğraf-sunumu) |
| Hesap oluşturma | Kayıt ekranı yok; yerel test/demo seed kullanır, canlı hesaplar [hesap betiğiyle](../db/hesap/hesap-ekle.sql) açılır. Canlıya demo seed yüklenmez | Uygulandı; [ADR-06](adr/06-demo-ve-canli-ortam.md) |
| Dart için kalite aracı | SonarQube Cloud Free ve yerel `dart analyze` ([ADR-02](adr/02-kalite-araci-sonarqube-cloud.md)) | Kabul; uygulanıyor (hoca görüşü doğrulanmadı) |
| Web yüzeyi | HTML/JS istemcisi (`web/`); `lib/web/` Flutter Web dondurulur | Kabul ([ADR-04](adr/04-cok-dilli-web-ve-servisler.md)) |
| Demo verisi canlı ortamda | Yüklenmez. Demo yerel ağda ve seed verisiyle yapılır; canlıda hesaplar `db/hesap/hesap-ekle.sql` ile açılır. Neden: seed parolası açık repoda yazılı, herkese açık sunucuda bu parolayla görevli hesabı olması herkesin görevli olarak girebilmesi demek | Kabul (24 Kasım, #202/#203 yorumları); gerekçe: [ADR-06](adr/06-demo-ve-canli-ortam.md) |
| Canlı ortamda HTTPS | Caddy ile HTTPS | Uygulandı; lider 11 Aralık'ta canlı kurulum ve uçtan uca akışı doğruladı ([durum](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257)); bu belge yeni bir canlı test yapıldığını iddia etmez |
| Web JS için Sonar kapsamı | `web/js/**` kapsam ölçümünde (#299): `web/tests/coverage.mjs` LCOV üretüyor, 13 Aralık'ta kapsam dışlaması kalktı (PR #380, 18 Aralık). Kalite kapısında yeni kod kapsamı koşulu bu yüzden web PR'larını kırmıyor | Uygulandı (#299, #380); [Sonar kaydı](kayitlar/sonarqube-puanlari.md) |
| E2E işinin zorunlu kontrol olması | E2E testleri CI'da koşuyor (#204, 9 Aralık'ta birleşti). Zorunlu kontroller şu an: SonarCloud Code Analysis, C# rapor-istatistik, Web testleri (22 Aralık `gh api` doğrulaması); E2E zorunlu kontrol değil | Öneri uygulanmadı; E2E CI'da sürüyor |
| Bilgi grafiği aracı (Graphify) | Kurulu ama kullanılmadı: hiçbir birleşmiş PR beyanında yok, repoda `graphify-out/` yok (12 Aralık kontrolü, [kullanım günlüğü](kayitlar/skill-ve-arac-kullanimi.md)) | Değerlendirildi; kullanılmadı |
