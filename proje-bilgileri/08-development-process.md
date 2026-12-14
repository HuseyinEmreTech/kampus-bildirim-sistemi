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
- Branch adları: `feature/<issue-no>-<kisa-ad>`; aynı biçimde `fix/`, `docs/`, `test/`, `chore/` (`scripts/gorev-kontrol.sh`, `DAL_RE`).
- Bir branch tek konuyu ele alır; bittiğinde PR açılır, incelenir, birleştirilir ve silinir.
- Her PR açıklaması şablonla doldurulur ve kayıt sayılır ([kayıt sistemi](10-ekip-ve-yol-haritasi.md#6-kayıt-sistemi)); GitHub kullanımı ve koruma kuralları: [ekip ve yol haritası](10-ekip-ve-yol-haritasi.md#4-githubda-ne-kullanıyoruz), [kod mimarisi ve korumalar](11-kod-mimarisi-ve-korumalar.md).
- Commit mesajları Türkçe ve önekli: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:` (`MESAJ_RE`). PR başlığı da bu biçimde ve sonunda `(#<issue-no>)` olur; squash yüzünden `main`'deki commit mesajı PR başlığıdır.
- Görev adımları [gorev-adimlari.md](ekip/gorev-adimlari.md)'deki gibi yürür. Yerel kancalar bir kez `bash scripts/hook-kur.sh` ile kurulur (`core.hooksPath = .githooks`): `pre-commit` → `gorev-kontrol.sh staged` (kod kuralları, sır dosyası), `commit-msg` → mesaj kuralı, `pre-push` → `gorev-kontrol.sh dal` (`origin/main`'e göre: dal adı, daldaki commit mesajları, kod değiştiyse önce `test:` commit'i ve test dosyası, günlük rapor uyarısı, kod kuralları ve sır dosyası, değişen Dart dosyalarında `dart format`; `main`'de çalışmaz). Kancalar atlanabildiği için aynı kontrol PR'da `Görev adımları` işinde de koşar.
- Haftalık düzenli commit; toplu son gece push'u yoktur.
- Her Pull Request incelenir; PR açıklaması "ne yaptım, hangi varsayımı yaptım, neyi bilmiyorum" özetini ve doküman güncelleme onayını içerir.

### Yığın PR'lar ve squash birleşme

Büyük bir iş, küçük PR'lara bölünmek için üst üste base'li zincir hâlinde açılabilir (yığın/stacked PR): her PR bir öncekinin dalını base alır. Örnek: hafta 5 veri katmanı zinciri `#52 → #60 → #61 → #62 → #63`.

Depo **yalnızca squash** birleşmeye izin verdiği için yığın PR'larda iki kural zorunludur (ayrıntı: [yığın PR birleşme süreci](kayitlar/2026-10-17-yigin-pr-birlesme-sureci.md)):

1. **Çocuğu önce `main`'e retarget et, sonra alt PR'ı birleştir.** Base dalı silinince GitHub çocuk PR'ı otomatik kapatır. Birleştirmeden hemen önce `scripts/pr-birlesme-kontrolu.sh <PR>` çalıştır; "güvenli" demeden `--delete-branch` kullanma.
2. **Alt PR squash'landıktan sonra üst dalı `main`'in üzerine getir** (`git rebase --onto origin/main <eski-base-tip>` ya da `merge --squash`). Aksi hâlde PR diff'i alt PR'ı tekrar gösterir.

> [!warning] Dal silme
> `gh pr merge --delete-branch` yalnızca **hiçbir açık PR o dalı base almıyorsa** kullanılır. Aksi hâlde GitHub bağımlı PR'ları kapatır ve yeniden açmaya izin vermez (2026-10-17 #60, 2026-11-01 #112/#114). Şüphedeysen dalı silmeden birleştir; temizliği sonra yap. Depoda `delete_branch_on_merge` açık olduğundan head dalı birleşince zaten silinir; bu yüzden 1. kural (önce retarget) atlanmaz.

> [!note] Orphan dal
> Bir PR'ın dalı `main` ile ortak geçmişe sahip değilse GitHub diff'i yanıltıcı olur ve merge "çakışma" verir. CI'daki **Dal geçmişi (orphan kontrolü)** adımı bunu yakalar; dalı `main`'den yeniden oluşturup yalnızca PR'ın dosyalarını taşıyın (2026-11-01 #132).

Rebase sonrası yeni commit onayı düşürür (`dismiss_stale_reviews`); **yeniden onay** gerekir ve birleştirmeden önce zorunlu kontroller beklenir (aşağıda).

### Birleştirme kuralları (`main` koruması)

Durum 12 Aralık 2026'da GitHub API'den okundu (`gh api repos/HuseyinEmreTech/kampus-bildirim-sistemi/branches/main/protection`):

| Kural | Değer |
| --- | --- |
| Birleştirme yöntemi | Yalnızca squash (depo ayarı: merge commit ve rebase kapalı); doğrusal geçmiş zorunlu |
| Onay | En az 1 onay; değişen yolun kod sahibinin onayı (`require_code_owner_reviews`, [CODEOWNERS](../.github/CODEOWNERS)) |
| Yeni commit gelince | Eski onay düşer (`dismiss_stale_reviews: true`) |
| Açık yorum | Bütün konuşmalar çözülmeden birleşmez |
| Zorunlu kontroller | `SonarCloud Code Analysis`, `C# rapor-istatistik`, `Web testleri` |
| Force-push, dal silme | `main`'de kapalı |
| Yönetici | Koruma yöneticiye uygulanmaz (`enforce_admins: false`). Lider onaysız (`--admin`) yalnızca iki durumda birleştirir ve nedenini PR'a yazar: 48 saat içinde inceleme gelmezse ya da düzeltme herkesin CI'ını kırıyorsa ([görev adımları](ekip/gorev-adimlari.md)) |
| Birleşince | Head dalı otomatik silinir (depo ayarı `delete_branch_on_merge`) |

Zorunlu olmayan kontroller (`kontrol`, `E2E`, güvenlik, Python, `Infrastructure PostgreSQL`, `Görev adımları`) de her PR'da koşar, ama GitHub kırmızı olanla birleştirmeyi kendisi engellemez. Yazar CI ve Sonar'ın yeşil olmasını bekler; lider kırmızı `Görev adımları` ile birleştirmez ([görev adımları](ekip/gorev-adimlari.md), adım 14).

## CI işleri (GitHub Actions)

Hepsi `pull_request`'te çalışır; `Görev adımları` dışındakiler `main`'e push'ta da çalışır. Flutter 3.47.0 (stable), PostgreSQL `postgres:16-alpine`, Python 3.12, .NET 10.

| Dosya | İş | Ne yapar |
| --- | --- | --- |
| `ci.yml` | `kontrol` | Orphan dal kontrolü; `adr-kontrol` ve `dokuman-kontrol` betiklerinin testleri ve kendileri (ikisi şimdilik yalnız uyarı); `compose-prod-test.sh`; `dart format --set-exit-if-changed`; `dart analyze --fatal-infos`; mimari test (`test/architecture_test.dart`); Dart paket testleri (`dart test -x bekliyor -x db`); `flutter test` (`packages/app`) |
| `ci.yml` | `E2E (PostgreSQL 16)` | Migration ve sahte seed, `dart test -t db`, Docker ile sunucu, `test/e2e` HTTP kabul testleri ([test rehberi](ekip/test-rehberi.md#6-github-actions)) |
| `ci.yml` | `PostgreSQL ve HTTP güvenlik` | Migration, `packages/infrastructure` tam test, seed, `dart run bin/server.dart` ve `test/security/check_http.py` |
| `ci.yml` | `Python report service` | `services/python-report-service` içinde `python -m pytest -q` |
| `ci.yml` | `C# rapor-istatistik` | `services/rapor-istatistik` içinde `dotnet test RaporIstatistik.slnx` |
| `ci.yml` | `Web testleri` | `web/tests/index.html` başsız Chrome'da açılır; sonuç `data-result="pass"` olmalı |
| `sonar.yml` | `sonar` | Migration, `scripts/kapsam.sh` (Dart ve Python testleri kapsamla), SonarQube Cloud taraması. Quality Gate sonucu `SonarCloud Code Analysis` kontrolü olarak gelir |
| `infrastructure-db.yml` | `Infrastructure PostgreSQL (3 paralel koşu)` | `packages/infrastructure` tam paketi gerçek PostgreSQL'de üç kez koşar; atlanan test varsa hata |
| `gorev-adimlari.yml` | `Görev adımları` | `gorev-kontrol-test.sh` ve `gorev-kontrol.sh pr <no>`: dal adı, commit mesajları, önce test, kod kuralları, PR başlığı, yapay zeka beyanı, adım kanıtı. PR açıklaması düzenlenince de çalışır |

**Canlıya otomatik dağıtım (CD) henüz yok.** Bugün CI yalnızca doğrular; hiçbir workflow canlı sunucuya bağlanmaz (kullanılan tek sır `SONAR_TOKEN`), canlı elle güncellenir. Otomatik dağıtım açık PR #326'da (#325, ADR-10 taslağı): `main`'de CI yeşil bitince `canli.yml` sunucuya yalnız `scripts/canli-guncelle.sh` çalıştırabilen bir anahtarla bağlanır. Canlı ortam: [ADR-06](adr/06-demo-ve-canli-ortam.md).

## Kalite

| Konu | Uygulama |
| --- | --- |
| Statik analiz | `dart analyze --fatal-infos` (CI'da `kontrol` işi); SonarQube Cloud her PR'da ve `main`'e push'ta Dart, Python ve `web/` kaynaklarını tarar (`sonar-project.properties`); yerel Community Dart'ı taramaz ([araştırma](kayitlar/sonarqube-puanlari.md#dart-desteği-araştırması-2026-09-30), [ADR-02](adr/02-kalite-araci-sonarqube-cloud.md)) |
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
- **Adlandırma:** `Metot_Senaryo_BeklenenSonuc`; gövde Arrange, Act, Assert. Bu üç parçalı biçim Dart testlerinin yaklaşık beşte üçünde var (436/721, 13 Aralık 2026, `main` `0e023a7`): 274'ü iki parçalı (`Senaryo_BeklenenSonuc`, metot adı yok), kalan 11'i alt çizgisiz, düz cümle ya da adı değişkenden gelir. Sayım: `git grep -E "(test|testWidgets)\(" -- '*.dart'` ile bütün çağrılar, adı `^[A-Za-z0-9]+(_[A-Za-z0-9]+){2,}$` kalıbına uyanlar üç parçalı sayıldı.
- **Geliştirme döngüsü:** Red, Green, Refactor. `@Tags(['bekliyor'])` ile işaretli kabul testi değiştirilmez; yalnızca etiketi kaldırılıp yeşile çevrilir.

Testlerin çalıştırılması (repo kökünden, `flutter pub get` sonrası):

| Ne | Komut | CI işi |
| --- | --- | --- |
| Mimari test (paket bağımlılık kuralları) | `dart test test/architecture_test.dart` | `kontrol` |
| Dart paketleri (domain, application, contracts, infrastructure, server) | Paket klasöründe `dart test -x bekliyor -x db` | `kontrol` |
| Gerçek PostgreSQL testleri | `DATABASE_URL` tanımlıyken `packages/infrastructure` içinde `dart test` (yalnız `db` etiketlileri: `dart test -t db`) | `E2E`, `PostgreSQL ve HTTP güvenlik`, `Infrastructure PostgreSQL` |
| Flutter istemcisi | `packages/app` içinde `flutter test` | `kontrol` |
| HTTP kabul (E2E, Python) | `E2E_BASE_URL=http://127.0.0.1:8080 python -m pytest test/e2e -v` ([test rehberi](ekip/test-rehberi.md)) | `E2E` |
| HTTP güvenlik | Sunucu açıkken `python3 test/security/check_http.py` | `PostgreSQL ve HTTP güvenlik` |
| Python rapor servisi | `services/python-report-service` içinde `python -m pytest -q` | `Python report service` |
| C# istatistik servisi | `services/rapor-istatistik` içinde `dotnet test RaporIstatistik.slnx` | `C# rapor-istatistik` |
| Web istemcisi | `web/` içinde `python3 -m http.server 8000`, tarayıcıda `http://localhost:8000/tests/index.html` | `Web testleri` |
| Kapsam (Sonar ile aynı sayı) | `bash scripts/kapsam.sh` | `sonar` |

## CI işleri

| İş | Adım ve denetlenen davranış |
| --- | --- |
| `CI / kontrol` | **Compose servisleri ve Caddy istatistik yönlendirmesi**: `bash scripts/compose-servisler-test.sh`, C# servisinin profil, kısıtlı veritabanı hesabı, ortak ağ/erişim sırrı ve yerel port ayarlarıyla birlikte `Caddyfile` içindeki `/api/stats/*` bloğunun `rapor-istatistik:8080` hedefine yönlendiğini sınar. `docker compose config` kullanır; konteyner açmaz, Docker motoru gerekmez. |

## Tamamlanma ölçütü (her PR için)

- [ ] Testler yazıldı ve geçiyor
- [ ] `dart format .` ve `dart analyze --fatal-infos` temiz; SonarQube bulguları çözüldü ya da gerekçelendirildi
- [ ] İlgili doküman güncellendi (ya da gerekmediği yazıldı)
- [ ] PR şablonundaki yapay zeka beyanı ve adım kanıtı dolduruldu ([yapay zeka kullanımı](09-ai-usage.md))
- [ ] Gizli bilgi yok

## Kararlar ve borç

- Geri dönülmesi zor kararlar ADR olarak yazılır ([ADR şablonu](adr/00-adr-template.md), [ADR-01](adr/01-dart-backend-postgresql.md)); yapay zekanın yazdığı ADR taslaktır, doğrulanır.
- Bilinen eksikler ve teknik borç, [haftalık kayıtlarda](haftalik/00-haftalik-index.md) açıkça listelenir.
