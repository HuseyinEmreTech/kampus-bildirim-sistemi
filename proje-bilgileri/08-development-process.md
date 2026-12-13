---
title: Geliştirme Süreci
durum: Taslak
son-guncelleme: 2026-12-13
---

# Geliştirme Süreci

← [İndeks](00-index.md)

## Yöntem

**Önce spec, sonra küçük iterasyonlar.**

- Kod yazılmadan önce kapsam, mimari ve domain dokümanları hazırlanır ([İndeks](00-index.md)).
- Sonrası haftalık küçük parçalardır: katman katman kod, her parçada test, statik analiz ve Pull Request incelemesi.
- Tek seferde büyük üretim yapılmaz; yapay zekanın ürettiği çıktıyı okuyup doğrulamak süre alır, parçalar küçük tutulur.
- Waterfall değil: "her şey bitince test" adımı, her commit sonrası tarama ve PR akışıyla çelişir.

## Git akışı

**Proje feature branch mantığıyla geliştirilir:** her özellik, düzeltme veya doküman işi kendi branch'inde yapılır, küçük bir Pull Request ile `main`'e birleşir.

- `main` doğrudan değiştirilmez; korumalıdır ve her zaman incelenmiş, çalışır durumdadır.
- Branch adları: `feature/<konu>`, `fix/<konu>`, `docs/<konu>`, `test/<konu>`.
- Bir branch tek konuyu ele alır; bittiğinde PR açılır, incelenir, birleştirilir ve silinir.
- Her PR açıklaması şablonla doldurulur ve kayıt sayılır ([kayıt sistemi](10-ekip-ve-yol-haritasi.md#6-kayıt-sistemi)); GitHub kullanımı ve koruma kuralları: [ekip ve yol haritası](10-ekip-ve-yol-haritasi.md#4-githubda-ne-kullanıyoruz), [kod mimarisi ve korumalar](11-kod-mimarisi-ve-korumalar.md).
- Commit mesajları açıklayıcıdır ve önek taşır: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`.
- Haftalık düzenli commit; toplu son gece push'u yoktur.
- Her Pull Request incelenir; PR açıklaması "ne yaptım, hangi varsayımı yaptım, neyi bilmiyorum" özetini ve doküman güncelleme onayını içerir.

### Yığın PR'lar ve squash birleşme

Büyük bir iş, küçük PR'lara bölünmek için üst üste base'li zincir hâlinde açılabilir (yığın/stacked PR): her PR bir öncekinin dalını base alır. Örnek: hafta 5 veri katmanı zinciri `#52 → #60 → #61 → #62 → #63`.

`main` koruması **yalnızca squash** birleşmeye izin verdiği için yığın PR'larda iki kural zorunludur (ayrıntı: [yığın PR birleşme süreci](kayitlar/2026-10-17-yigin-pr-birlesme-sureci.md)):

1. **Çocuğu önce `main`'e retarget et, sonra alt PR'ı birleştir.** Base dalı silinince GitHub çocuk PR'ı otomatik kapatır. Birleştirmeden hemen önce `scripts/pr-birlesme-kontrolu.sh <PR>` çalıştır; "güvenli" demeden `--delete-branch` kullanma.
2. **Alt PR squash'landıktan sonra üst dalı `main`'in üzerine getir** (`git rebase --onto origin/main <eski-base-tip>` ya da `merge --squash`). Aksi hâlde PR diff'i alt PR'ı tekrar gösterir.

> [!warning] Dal silme
> `gh pr merge --delete-branch` yalnızca **hiçbir açık PR o dalı base almıyorsa** kullanılır. Aksi hâlde GitHub bağımlı PR'ları kapatır ve yeniden açmaya izin vermez (2026-10-17 #60, 2026-11-01 #112/#114). Şüphedeysen dalı silmeden birleştir; temizliği sonra yap.

> [!note] Orphan dal
> Bir PR'ın dalı `main` ile ortak geçmişe sahip değilse GitHub diff'i yanıltıcı olur ve merge "çakışma" verir. CI'daki **Dal geçmişi (orphan kontrolü)** adımı bunu yakalar; dalı `main`'den yeniden oluşturup yalnızca PR'ın dosyalarını taşıyın (2026-11-01 #132).

Force-push onayı düşürdüğü için rebase sonrası **yeniden onay** gerekir; birleştirmeden önce zorunlu kontrol (`SonarCloud Code Analysis`) beklenir.

## Kalite

| Konu | Uygulama |
| --- | --- |
| Statik analiz | Her kod commit'inden sonra `dart analyze` ve `flutter analyze`; Dart taraması için SonarQube Cloud (ücretsiz plan) önerilir; yerel Community Dart'ı taramaz ([araştırma](kayitlar/sonarqube-puanlari.md#dart-desteği-araştırması-2026-09-30)) |
| Bulgular | Toplu değil tek tek çözülür; her bulgu için hangi yolun seçildiği kaydedilir |
| 0 referanslı metot | Bırakılmaz; beklenmedik yerde çalışan kod olmaz |
| Karmaşıklık | Bir metot bir görev; iç içe koşul yerine erken çıkış |
| Sabitler | Sihirli sayı yok; limitler sabit veya yapılandırma |
| Pull Request | Başkası okur; PR küçük tutulur |

Tarama puanları ve çözülen bulgular [SonarQube puanları](kayitlar/sonarqube-puanlari.md) dosyasında ve PR açıklamalarında tutulur.

## Test

- **Birim testleri:** domain ve servisler, her kural için.
- **Entegrasyon testi:** gerçek PostgreSQL konteyneriyle, en az bir uçtan uca akış.
- **Yarış durumu testi:** iki görevli aynı anda üstlenmeye çalışır ([Rule 02](03-domain-design.md#kurallar-rules)).
- **Sıfır veri testi:** sistem boşken listeler boş döner ve ekranlar boş durumu gösterir.
- **Adlandırma:** `Metot_Senaryo_BeklenenSonuc`; gövde Arrange, Act, Assert.
- **Geliştirme döngüsü:** Red, Green, Refactor.

## CI işleri

| İş | Adım ve denetlenen davranış |
| --- | --- |
| `CI / kontrol` | **Compose servisleri ve Caddy istatistik yönlendirmesi**: `bash scripts/compose-servisler-test.sh`, C# servisinin profil, kısıtlı veritabanı hesabı, ortak ağ/erişim sırrı ve yerel port ayarlarıyla birlikte `Caddyfile` içindeki `/api/stats/*` bloğunun `rapor-istatistik:8080` hedefine yönlendiğini sınar. `docker compose config` kullanır; konteyner açmaz, Docker motoru gerekmez. |

## Tamamlanma ölçütü (her PR için)

- [ ] Testler yazıldı ve geçiyor
- [ ] Statik analiz çıktısı eklendi, bulgular çözüldü ya da gerekçelendirildi
- [ ] İlgili doküman güncellendi (ya da gerekmediği yazıldı)
- [ ] Yapay zeka kullanıldıysa [kayıt](09-ai-usage.md) eklendi
- [ ] Gizli bilgi yok

## Kararlar ve borç

- Geri dönülmesi zor kararlar ADR olarak yazılır ([ADR şablonu](adr/00-adr-template.md), [ADR-01](adr/01-dart-backend-postgresql.md)); yapay zekanın yazdığı ADR taslaktır, doğrulanır.
- Bilinen eksikler ve teknik borç, [haftalık kayıtlarda](haftalik/00-haftalik-index.md) açıkça listelenir.
