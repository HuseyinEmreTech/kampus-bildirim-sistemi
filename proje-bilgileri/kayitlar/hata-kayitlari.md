---
title: Hata Kayıtları
durum: Güncel
son-guncelleme: 2026-12-10
---

# Hata Kayıtları

← [İndeks](../00-index.md)

Yapılan her hata burada kayıtlıdır: ne oldu, neden oldu, nasıl fark edildi, nasıl düzeltildi, tekrarını önlemek için ne yapıldı. Amaç suçlamak değil, öğrenmek ve zorluklar ve çözümler bölümünü gerçek verilerle beslemek.

## Yapay zeka hataları

Yapay zekanın yanıldığı yerler. Çıktının okunup doğrulandığının kanıtıdır.

| Tarih | Nerede | Ne oldu | Kök neden | Nasıl fark edildi | Düzeltme | Önlem |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-09-25 | Ders deposunu inceleme | README'de olmayan bir GitHub bağlantısı uydurdu | Kaynakta olmayan bilgiyi tamamlama | Bağlantı kaynak dosyada aranınca bulunamadı | Yalnızca depodaki dosyalar kaynak alındı | Her iddiaya kaynak dosya yazmak |
| 2026-09-30 | Katman diyagramı | Bağımlılık yönü ters yazılmıştı (`Domain` → `Infrastructure`) | Katman sırasının bağımlılık yönü sanılması | Ders materyalindeki Clean Architecture tanımıyla karşılaştırınca | `Domain` hiçbir katmana bağlı olmayacak biçimde düzeltildi ([mimari](../02-architecture-overview.md#katmanlar)) | Mimari diyagramları Mermaid ile okunabilir çizmek ve yönü açık yazmak |
| 2026-09-30 | Veritabanı gerekçesi | "Firebase yasak" gibi okunabilecek bir yorum yazmıştı | Çıkarımın kural gibi sunulması | Ders şartı yeniden okununca (SQL, NoSQL, bellek içi serbest) | Yorumun bir çıkarım olduğu belirtildi ([ADR-01](../adr/01-dart-backend-postgresql.md)) | "Ders söyledi" ile "çıkarım" ayrımını yazmak |
| 2026-09-30 | Doküman bağlantıları | `adr/` ve `journal/` klasör bağlantıları çözülemiyordu; iki dosya hiçbir yerden bağlanmamıştı | Klasöre bağlantı verilmesi, günlük dosyasının indekse eklenmemesi | Obsidian CLI taraması (çözülemeyen bağlantılar ve yetim dosyalar) | Bağlantılar dosyalara yönlendirildi; günlük haftalık kayıtlara birleştirildi | Doküman eklerken Obsidian CLI taramasını çalıştırmak |
| 2026-11-01 | Kalan işler planı (#166, #94) | Plan fotoğrafı giriş yapmış herkese açıyor ve sunucunun contracts'a bağlanmayacağını söylüyordu; ilki Rule 01 ile, ikincisi `11-kod-mimarisi` gerekçesiyle çelişti | Issue'lar açılmadan önce güvenlik ve mimari dokümanları tam okunmadı | Vault okunurken dokümanlar kararlarla karşılaştırılınca | #166'ya sahiplik denetimi eklendi; contracts için doküman güncellendi | Karar yazmadan önce ilgili kural dokümanını oku; plandaki kararları dokümanla karşılaştır |
| 2026-12-09 | E2E zinciri incelemesi (OpenCode alt ajanı, DeepSeek V4.1 Flash) | Alt ajan "#252 + #206 + #204 birlikte E2E 8/8" bildirdi; üçü birleşince `main`'de E2E işi `NameError: name 'os' is not defined` ile kırıldı | Ajanın birleşik simülasyonda hangi test ağacını koştuğu **doğrulanmadı**; raporda #204'ün test ağacını ayrıca `git archive` ile çıkarıp koştuğu yazıyor | Birleşmeden sonra `main`'deki CI koşusu | [#280](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/280) eksik `import os`'u geri ekledi; CI'da E2E 8/8 | Alt ajanın "birlikte geçti" iddiasını birleşik ağaçta kendin koş; birleşmeden sonra `main` CI'ını bekle |

## Süreç hataları

Bizim yaptığımız hatalar.

| Tarih | Nerede | Ne oldu | Kök neden | Nasıl fark edildi | Düzeltme | Önlem |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-09-30 | `.gitignore` | Ders deposu klasörü adı yanlış yazıldığı (`devolopment`) için ignore edilmiyordu | Yazım hatası | `git status` klasörü gösterince | Ad düzeltildi | Ignore kuralını `git check-ignore` ile test etmek |
| 2026-09-30 | Repo görünürlüğü | Kişisel ders notlarının herkese açık repo'da olma riski geç fark edildi | Repo görünürlüğünün kontrol edilmemesi | `gh repo view` ile görünürlük kontrol edilince | Kişisel notlar ayrı ve ignore edilen bir klasöre taşındı; hiçbiri push edilmemişti | Push öncesi kontrol listesi |
| 2026-09-30 | Ortam dokümanı | 25 Eylül notlarından doğrulanmadan aktarıldı: "SonarQube imajı henüz çekilmedi" yazıyordu, oysa imaj yerelde vardı; VS Code ve Claude Code sürümleri de eskiydi | Eski notun güncel doğrulama olmadan kopyalanması | Ortamı sorunca komutlarla yeniden okuyunca (`podman images`, sürüm komutları) | Doküman komut çıktılarıyla yeniden yazıldı; port çakışma riski de eklendi ([ortam](../07-development-environment.md)) | Ortam bilgisini her zaman komutla doğrulayıp tarih yazmak |
| 2026-10-15 | PR #33 (sunucu iskeleti) | Görev "yalnızca health check" iken paylaşılan CI/Sonar dosyaları değiştirildi: `.github/workflows/sonar.yml` silindi, `sonar-project.properties` kişisel SonarCloud projesine (`cagdas3307_...`) çevrildi, `ci.yml`'den "Biçim" adımı kaldırıldı, `campus_server` paketi `server` olarak yeniden adlandırıldı ve `packages/server/pubspec.lock` eklendi | Ortak yapılandırmanın görev kapsamına dahil edilmesi; kişisel taramayı çalıştırma ihtiyacı | PR diff'i incelenirken; ayrıca zorunlu `SonarCloud Code Analysis` kontrolünün hiç üretilmemesi | Yorumla request-changes istendi: dosyaları geri getirip kapsamı `bin/server.dart` ile sınırlaması istendi. `main` koruması gereği PR BLOCKED kaldı | Paylaşılan CI/Sonar dosyalarına görev kapsamı dışında dokunma kuralı ([kod mimarisi ve korumalar](../11-kod-mimarisi-ve-korumalar.md#31-paylaşılan-ci-ve-sonar-dosyaları)); PR diff'ini bu dosyalar için ayrıca kontrol etmek |
| 2026-10-15 | PR #34 (Database) | SonarCloud kalite kapısı "yeni kod kapsamı %14.3 (< %80)" ile kırmızı | `Database`'in gövdesi yalnızca `@Tags(['db'])` testleriyle kaplanmıştı; bu testler CI'da (`DATABASE_URL` yok) atlanıyor | SonarCloud kalite kapısı mesajı | Yorumla request-changes istendi: CI'da koşan birim testler eklemesi istendi | Yeni kod kapsamını CI'da koşan testlerle sağlamak; yalnızca `db` etiketli testlere güvenmemek |
| 2026-10-17 | Yığın PR #60 (create) | Base bloğu (`resolved` dalı) `--delete-branch` ile silinince GitHub #60'ı otomatik kapattı; PR kapalıyken force-push edildiği için "branch was force-pushed or recreated" hatasıyla yeniden açılamadı | Yığın PR'da base dalını silmenin çocuğu kapatacağının bilinmemesi | PR zaman çizelgesinde `base_ref_deleted` → `closed`; `gh pr reopen` hatası | Dal, PR'ın kayıtlı head'ine geri alındı, PR yeniden açıldı, sonra rebase'li hali push edildi | Yığın PR'da alt PR birleşmeden **önce** çocuğun base'ini `main`'e retarget etmek ([yığın PR süreci](2026-10-17-yigin-pr-birlesme-sureci.md)) |
| 2026-10-17 | Yedek PR #69 (create) | Base dalı silinen #60 yerine lead'in kendi açtığı yedek PR #69 birleşemedi | Yazarın kendi PR'ını onaylayamadığı kuralının gözden kaçması | `gh pr review` hatası ("Can not approve your own pull request") | Yedek PR kapatıldı, asıl PR (#60) kurtarıldı | Değiştirme/yedek PR'ı başka bir üye açsın; ya da asıl PR kurtarılsın |
| 2026-11-01 | Yığın PR #111→#112, #113→#114 | Alt PR `--delete-branch` ile birleşince base dalı silindi; GitHub #112 ve #114'ü otomatik kapattı, yeniden açmaya izin vermedi | 17 Ekim dersinin uygulanmaması: dal silmeden önce bağımlı PR kontrolü yapılmadı | PR zaman çizelgesinde `base_ref_deleted` → `closed`; `gh pr reopen` hatası | İçerik aynı head ile #152 ve #154 olarak yeniden açıldı, onaylandı ve main'e birleşti; kod kaybı yok | `scripts/pr-birlesme-kontrolu.sh` eklendi (dalı base alan açık PR varsa 1 ile çıkar); CI'a **orphan dal** kontrolü eklendi; [yığın PR kuralı](../08-development-process.md#yığın-prlar-ve-squash-birleşme) güncellendi |
| 2026-12-09 | [#206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206) + [#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204) (E2E) | #206 `conftest.py`'den `import os`'u kaldırdı, #204 aynı dosyaya `os.environ` kullanan kod ekledi. Metin çakışması çıkmadı; iki squash birleşmesinden sonra `main`'de E2E kırmızı | Aynı dosyayı değiştiren iki PR ayrı ayrı doğruydu; birleşik hâl hiç çalıştırılmadı. Aynı hata yığın dalında bir kez düzeltilmişti (10454fa), squash'ta yeniden ortaya çıktı | `main` CI'ı ("Zorunlu modda kapalı sunucuyu doğrula" adımı) | [#280](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/280): tek satır, CI kıran düzeltme olarak `--admin` ile | Birbirine bağlı PR'ları sırayla birleştirirken her birinden sonra `main` CI'ını bekle; birkaç yeşil koşudan sonra E2E zorunlu kontrol yapılacak |
| 2026-12-09 | [#207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207) `compose.prod.yaml` | "main'i birleştir" commit'i (9c7dc9e) `python-report-service` bloğunu çakışma çıkarmadan `networks:` altına taşıdı; compose dosyayı reddediyordu, canlı ortam açılmazdı. PR'daki "healthy" kanıtı birleştirmeden önceki hâle aitti | Git YAML'ı yapı olarak değil satır olarak birleştirir; birleştirmeden sonra `compose config` yeniden çalıştırılmadı | İnceleme alt ajanı compose şemasıyla doğruladı, lider YAML'ı ayrıştırarak teyit etti | Blok `services:` altına geri alındı | `scripts/compose-prod-test.sh`'a "her servis bloğu `services:` altında" kontrolü eklendi (önce kırmızı görüldü) |
| 2026-12-10 | [#260](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/260) + [#267](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/267) (OpenAPI) | Fotoğraf ucu router'da `/files/<id>/<name>`, spec'te `/files/{reportId}/{name}` yazıyordu | İki PR paralel yazıldı; spec'i router ile karşılaştıran test #267 ile geldi | #267'nin `openapi_listsEveryRoute` testi, #260 `main` ile güncellenince kırmızı oldu | Spec'teki parametre adı router ile eşitlendi | Test işini yaptı: spec ile router arasındaki her fark artık CI'da yakalanıyor |
| 2026-12-10 | [#277](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/277) + [#278](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/278) (mobil) | #277 `AuthController`'a zorunlu `api` parametresi ekledi; #278'in kabuğu `AuthController`'ı API istemcisi olmadan kuruyor. İki PR birlikte derlenmiyordu | Aynı sınıfı kullanan iki paralel iş; imza değişikliği haber verilmeden yapıldı | Yusuf'un incelemesi (8 Aralık), lider iki dalı birleştirip `flutter analyze` çalıştırınca 2 derleme hatası | `api` isteğe bağlı oldu (`null` ise çıkışta sunucu çağrılmaz); önce kırmızı test, sonra düzeltme. Birlikte 174 test yeşil | Ortak sınıfın imzasını değiştiren PR, o sınıfı kullanan açık PR'larla birlikte derlenerek denenir |
| 2026-12-09 | Lider PR'ları [#274](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/274)-[#276](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/276) | 77 saat boyunca atanan inceleyiciden yanıt gelmedi | Ekip kendi PR'larına odaklıydı | İnceleme süresi takibi | Lider PR kuralına göre gerekçe yazılıp `--admin` ile birleştirildi | Kural işledi; inceleme sonradan yapılabilir |

## Dersler

- Kaynağı olmayan bilgiyi yazma; "doğrulanmadı" de.
- Yönlü şemaları (bağımlılık gibi) kaynakla karşılaştır.
- Her ignore kuralını ve her bağlantıyı bir araçla doğrula.
- Push etmeden önce görünürlüğü ve içeriği kontrol et.
- Paylaşılan CI/Sonar dosyalarına görev kapsamı dışında dokunma. Özellikle `.github/workflows/sonar.yml` **silinemez**: zorunlu `SonarCloud Code Analysis` kontrolünü yalnızca o üretir, silinirse hiçbir PR birleşemez.
- Yeni kodun test kapsamını CI'da gerçekten koşan testlerle sağla; yalnızca `@Tags(['db'])` gibi CI'da atlanan testlere güvenme.
- **Yığın PR:** alt PR squash'lanmadan önce çocuğun base'ini `main`'e al; base dalını silmek çocuğu otomatik kapatır. Alt PR birleşince üst dalı `main`'in üzerine rebase et (squash-only + linear history).
- **Kendi PR'ını onaylayamazsın:** değiştirme/yedek PR'ları başkası açsın; force-push onayı düşürür, birleştirmeden önce yeniden onayla ve zorunlu kontrolü bekle.
- **Çakışmada iki bağımsız özelliği de koru:** aynı dosyaya dokunan iki ayrı iş birleşirken birini diğerine feda etme.
- **İnceleme notları:** `required_conversation_resolution` açıkken inline yorum merge'i bloklar; notları inceleme gövdesine yaz.
- **Tek sahipli yollarda yedek yok:** `/packages/domain/`, `/packages/application/`, `/packages/contracts/`, `/test/` yollarının tek sahibi lead. Lead buralarda PR açarsa hiç kimse CODEOWNER onayı veremez; bu dört yola ikinci sahip eklenmeli.
- **Çakışmasız birleşme de bozabilir:** aynı dosyaya dokunan iki PR'dan biri bir şeyi kaldırıp diğeri ona dayanırsa git sessizce birleştirir. Birleşmeden sonra `main` CI'ını bekle; YAML gibi yapılı dosyalarda birleşme sonrası doğrulama komutunu (`compose config`) yeniden çalıştır.
- **İmza değişikliği paylaşılan sınıflarda:** bir sınıfın kurucusunu değiştiren PR, o sınıfı kullanan açık PR'larla birlikte derlenip denenmeli.

## PR beyanlarından derlenen doğrulama kayıtları (6 Aralık taraması)

| Kaynak | Gözlenen sorun | Müdahale ve doğrulama |
| --- | --- | --- |
| [PR #14](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/14) | AI taslağı dönem süresi ve backend tercihini kapsamla farklı ele aldı | İnsan 16 hafta yerine 15 haftayı ve Dart backend kararını korudu. |
| [PR #207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207) | Python servisi location.place beklerken çekirdek place döndürüyor | Gerçek çekirdek yanıtıyla eşleme ve test verisi düzeltildi. Sorunun AI kaynaklı olduğu ayrıca doğrulanmadı. |
| [PR #206 incelemesi](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206#issuecomment-7126315080) | E2E yardımcısı pytest conftest modülünü içe aktarıyordu, fotoğraf testi Türkçe mesaja bağlıydı | İnceleme modül bağımlılığını ters çevirme ve code/details kontrolünü koruma düzeltmesi istedi. Düzeltmenin birleşmesi bekleniyor. |

Bu satırlar özgün PR beyanlarından derlendi. AI'ya atfedilemeyen bir kod sorunu AI hatası olarak kesinleştirilmedi.

### Diğer üyelerin beyan ettiği AI düzeltmeleri

| Kişi / kaynak | AI çıktısındaki sorun | Kontrol ve düzeltme | Tekrarını önleme |
| --- | --- | --- | --- |
| Hüseyin Emre, [#248](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/248) | Alt ajan #207’deki kırmızı denetimi Müberra’nın hatasına bağladı. | Ana inceleme betiği izleyince girintili maddelerin okunmadığını buldu; eski betikte önce kırmızı test, sonra düzeltme yapıldı. | Bir bulguyu kişiye bağlamadan denetim aracını ve gerçek girdiyi kontrol et. |
| Ertuğrul, [#53](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/53) | Gereksiz bakeOrientation çağrısı üretildi. | JPEG çözücüsünün yönü zaten uyguladığı doğrulandı; çağrı kaldırılınca yön testi geçti. | Dönüştürme önermeden paket davranışını gerçek testle kontrol et. |
| Yusuf, [#272](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/272) | Yapay zekâ ilk cihaz turunu görevdeki sürüm yerine kişisel tasarım sürümünde yaptırdı. | İlk tur sayılmadı; görev sürümüyle yeniden denendi. Sunucusuz demo turunun sınırları açıkça yazıldı. | Test başlangıcında commit, derleme türü ve backend’i kaydet. |
| Kerem, [#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204#issuecomment-7263009641) | #206 yığını birleştirilirken import os kaldırıldı; zorunlu kip NameError verdi. | 10454fa importu geri ekledi. Güncel yığında kapalı sunucu kontrolü ve Actions DB/Docker adımları geçti. Kalan HTTP hatası ayrı bağımlılıktır. | Birleştirme sonrasında davranış kontrolünü tekrar çalıştır; önceki ağacın sonucunu yeni ağaca taşıma. |

Her satır ilgili yazarın PR beyanına dayanır. AI kaynaklı olduğu doğrulanmayan #207 alan eşleme sorunu, yukarıdaki tabloda teknik gözlem olarak kalır; kişiye veya modele kesin hata atfı yapılmaz.
