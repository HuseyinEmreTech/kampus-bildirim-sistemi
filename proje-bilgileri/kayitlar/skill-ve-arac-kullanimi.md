---
title: Skill, Plugin ve Araç Kullanım Günlüğü
durum: Güncel
son-guncelleme: 2026-12-12
---

# Skill, Plugin ve Araç Kullanım Günlüğü

← [İndeks](../00-index.md) · Ne oldukları ve neden kullanıldıkları: [Skill kataloğu](skill-katalogu.md)

Her hafta hangi Skill'in **nerede, neden** kullanıldığı ve **sonucu** burada tutulur. Yalnızca gerçekten kullanılanlar yazılır.

## Kullanılan araçlar

Kaynak: birleşmiş PR açıklamalarındaki yapay zeka beyanı (12 Aralık 2026, 206 birleşmiş PR). Model adları beyanda yazıldığı gibidir; beyanda olmayan model tahmin edilmedi.

| Araç | Model (beyandaki adıyla) | Beyan eden, birleşmiş PR sayısı | Ne için |
| --- | --- | --- | --- |
| Claude Code | Claude Opus 5.5 (68 PR), Claude Sonnet 5.5 (20 PR); 76 PR'da yalnızca "Claude" yazıyor, model sürümü yok | Ertuğrul 50, Yusuf 40, Çağdaş 39, Hüseyin Emre 23, Murat 6; Kerem 1 (#132, yalnızca "Claude", arayüz yazılmamış) | Kod, test, doküman, inceleme |
| OpenCode | DeepSeek V4 Pro (8), DeepSeek V4.1 Flash (10; 7'sinde Claude Code'un alt ajanı olarak), GLM-5.3 Flash (5), Kimi K2.7 Code (3: #51, #72, #73); #133'te model yazılmamış | Hüseyin Emre 27 | PR inceleme ve birleştirme, doküman, Sonar teşhisi, denetimde olgu toplama |
| GitHub Copilot (Copilot SDK, VS Code) | gpt-6-luna (5), mai-code-2-flash (1, #207) | Müberra 5 | Web listesi, Python servisi, DTO'lar |
| OpenAI Codex (Codex Desktop) | GPT-6 | Kerem 8 | E2E, CI, giriş sınırı, fixture ayrımı, README/AI kayıtları |
| Gemini | Model sürümü yok | PR beyanında yok; kaynak Çağdaş'ın [15 Ekim günlük raporu](../ekip/raporlar/cagdas3307/2026-10-15.md) | İlk sunucu iskeleti ve SonarCloud kurulumu |
| Obsidian | - | - | Doküman vault'u |
| GitHub CLI (`gh`) | - | - | Repo, issue ve PR durumunu kontrol etme |
| Web araması (Claude Code aracı) | - | - | Bir aracın gerçek olup olmadığını doğrulama (Graphify) |

Nasıl sayıldı: `gh pr list --state merged --limit 500 --json number,author,body` ile 206 PR alındı; her PR'da "Araç ve model" (yoksa "Araç/model" ya da "- Araç:") satırı okundu ve araç/model adı arandı. Bir PR birden fazla model yazıyorsa her birine sayıldı. 14 PR'da beyan yok (#24, #26-#29, #31, #39, #50, #71, #75, #76, #95, #96, #208; hepsi Hüseyin Emre). #51'in satırı "Claude Code (OpenCode / kimi-k2.7-code)" diyor; model OpenCode'un olduğu için OpenCode'a sayıldı. Çağdaş #113'te VS Code Copilot'un otomatik tamamladığı satırları sildiğini yazıyor; araç satırında olmadığı için tabloya sayılmadı.

Arayüz ("Geliştirme ortamı" alanından): Hüseyin Emre T3 Code; Yusuf, Murat ve Ertuğrul Claude masaüstü uygulaması; Çağdaş claude.ai ve VS Code; Müberra VS Code; Kerem Codex Desktop. Kerem #277 ve #288'de GitHub yazma işlemleri için Codex'in Computer Use özelliğini kullandığını yazıyor.

## Kurulu eklentiler

| Eklenti | Sürüm | Ne içerir | Projede |
| --- | --- | --- | --- |
| `gorev-kontrol` (proje skill'i) | Repoda, sürüm yok (`.claude/skills/gorev-kontrol/`) | `scripts/gorev-kontrol.sh` ile görev adımlarını denetler | PR beyanlarında en çok geçen skill; ayrıntı [katalogda](skill-katalogu.md) |
| Obsidian skill'leri | Eklenti değil, ayrı skill olarak kurulu; sürüm doğrulanmadı | 5 Obsidian Skill'i | `obsidian-cli`, `obsidian-bases` kullanıldı |
| `superpowers` | 7.0.2 (12 Aralık, lider makinesi; ilk kayıtta 6.4.1) | Süreç Skill'leri | `brainstorming`, `writing-plans`, `systematic-debugging`, `verification-before-completion`, `test-driven-development` kullanıldı; `using-superpowers` otomatik |
| `ponytail` | 5.3.2 (12 Aralık, lider makinesi; ilk kayıtta 4.8.4) | Sadelik Skill'leri | Otomatik "full" modda etkin; #235 ve #237'de bilinçli kullanıldı |
| Ruflo (MCP sunucusu) | - | Çoklu ajan, bellek, komut aileleri | Projede kullanılmadı; 12 Aralık'ta kurulu değil |

## Otomatik etkin olanlar

Çağırmasak da yanıtları etkiledikleri için dürüstlük gereği yazılır:

| Ne | Nasıl etkin | Etkisi |
| --- | --- | --- |
| `ponytail` (full) | Oturum başlangıç kancası | Basit çözümü ve kısa yanıtı zorlar; gereksiz karmaşıklığı azaltır |
| `using-superpowers` | Oturum başlangıç kancası | İlgili Skill varsa yanıttan önce çağrılmasını şart koşar |

## Haftalık kullanım

### Hafta 2 (25 Eylül 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 2026-09-25 | `obsidian-bases` | Kişisel ders notları | Notları hafta ve konuya göre listeleyen görünümler | Görünümler kuruldu | Yok |
| 2026-09-25 | `obsidian-cli` | Kişisel ders notları | Vault'a bağlanıp notları doğrulamak | Vault doğrulandı | Yok |
| 2026-09-25 | Claude Code | Ders deposunu inceleme | Hocanın doküman biçimini ve yöntemini çıkarmak | Biçim çıkarıldı | Uydurma bağlantı ([hata kaydı](hata-kayitlari.md)) |

### Hafta 3 (30 Eylül 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 2026-09-30 | `obsidian-cli` | `proje-bilgileri` vault taraması | Çözülemeyen bağlantı, yetim ve çıkışsız dosyaları kanıtlı bulmak | `adr/`, `haftalik/` klasör bağlantıları ve yetim günlük bulundu; düzeltildi, sonrasında sıfır | Klasöre bağlantı Obsidian'da çözülmüyor: dosyaya bağlantı verildi |
| 2026-09-30 | `obsidian-cli` | Vault kayıtları ve yeniden tarama | Obsidian'daki vault yollarını doğrulamak ve düzeltmek; bağlantı ve yetim taraması | Vault yolları düzeltildi; tüm vault'larda çözülemeyen bağlantı yok | Obsidian URI ile vault kaydı çalışmadı; yapılandırma dosyası yedekli düzenlendi |
| 2026-09-30 | `superpowers:brainstorming` | Proje önceliklerinin tartışılması | Uygulamadan önce niyeti ve fikirleri netleştirmek | Öncelik listesi ve izleme sistemi fikri | Yok |
| 2026-09-30 | Web araması | Graphify değerlendirmesi | Aracın gerçek olup olmadığını ve ne yaptığını doğrulamak | Araç gerçek; tanıtım iddiaları doğrulanmadı | Kaynaklar tanıtım yazıları; doğrudan doğrulanamadı |
| 2026-09-30 | Podman, SonarQube Web API | SonarQube doğrulaması | Yeni konteyner başlatıp durumu ve dil/kural listesini sorgulamak | SonarQube çalışıyor; Dart dili yok (0 kural) | Yok; deneme konteyneri silindi |
| 2026-09-30 | Claude Code | Doküman yazımı ve kayıt sistemi | Kapsam, mimari, domain, API, kayıt dosyaları | `proje-bilgileri` ilk sürümü | 4 hata kaydedildi ([hata kayıtları](hata-kayitlari.md)) |

### Hafta 4 (5-11 Ekim 2026)

Bu hafta için günlük rapor yok; araç/skill kaydı tutulmadı. Uydurulmadı.

### Hafta 5 (12-18 Ekim 2026)

Not: Bu haftanın günlük raporlarında **skill adı** yazılmamış; tablo araç/model düzeyinde ve raporlardaki kanıta dayanıyor.

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 2026-10-12 | Claude Code (Claude) | #17 şema planı, `compose.yaml`, V1 şema taslağı, Rule 02 SQL eşzamanlılık denemesi | Plan ve taslak üretimi | Plan ve dosyalar; "onaysız push yok" kuralı kondu | Onaysız push |
| 2026-10-15 | Gemini | Shelf sunucu iskeleti, `/health`, CORS; SonarCloud kurulumu | Sunucu iskeleti | İskelet çalıştı | Ortak dosyalara (CI, Sonar, `pubspec.yaml`) kapsam dışı dokunuldu |
| 2026-10-15 | Claude Code (Claude) | `Database` sınıfı ve testleri, `postgres` paket ayarları | Veritabanı katmanı | Kod ve testler | Yok |
| 2026-10-15 | Claude Code (Claude) | #21 liste ve oluşturma ekranı: plan, test (önce kırmızı), kod | Mobil arayüz | 2 PR; 314 satır 300'ün altına indirildi | Plan gösterilmedi, yazdırılıp onaylandı |
| 2026-10-16 | Claude Code (Claude) | Dal güncelleme/çakışma çözme, açık PR hata ve güvenlik incelemesi | Bakım | PR'lar güncellendi | Yok |
| 2026-10-16 | Claude Code (Claude) | Oturum durumu (`AuthController`, `Session`): plan, test, kod | Mobil auth | Testler kırmızıdan yeşile | Yok |
| 2026-10-17 | Claude Code (Claude) | Rebase, test önce, ölçüm hazırlığı, hata incelemesi | Bakım/kalite | V5'teki NULL/CHECK açığını test yakaladı | Yok |
| 2026-10-17 | Claude Code (Claude) | #19 auth planı, kod, testler; istek sınırı, güvenlik başlıkları, JSON günlük | Sunucu auth | 4 dal (PR #67, #80, #81, #82) | İlk denemede eksik import ve test dönüş tipi hatası |
| 2026-10-18 | Claude Code (Claude) | Arayüz sınıfını test önce yazma, Caddy/günlük ayarları, kurtarma tatbikatı, rehber | Altyapı | Tatbikat ve rehber | Yedek dosya izinleri (`chmod 600` gerekti) |
| 2026-10-18 | GitHub Copilot (gpt-6-luna) | #22 responsive bildirim listesi ve widget testleri | Mobil arayüz | Kod ve testler; kapsam dışı demo verisi kaldırıldı | İlk testte import ve seçici sorunları |

### Hafta 6 (19-25 Ekim 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 2026-10-19 | Claude Code (Claude) | #20 hata eşleme, listeleme ve üstlenme uçları; #80-#82 PR açıklamaları; SonarCloud hatası | Sunucu API | Kod ve testler; PR'lar | 300 satır sınırı için iş bölündü |
| 2026-10-21 | Claude Code (Claude) | #77/#78'in 2. parçaları, Chrome'da çalıştırma, günlük rapor | Mobil | PR #97, #98 hazırlandı | `lib/ortak/` taşımasından çakışma |
| 2026-10-21 | OpenCode (DeepSeek V4.1 Flash) | PR inceleme ve birleştirme, issue güncelleme, doküman/ADR, token kaydı | Süreç | Birleşmeler ve dokümanlar; oturum tokenı 10.741.727 | Yok |
| 2026-10-24 | OpenCode (DeepSeek V4.1 Flash); `systematic-debugging`, `github-code-review`, `using-superpowers` (otomatik) | PR #97-#99 denetimi; SonarCloud kapsam hatasının teşhisi ve düzeltmesi; PR şablonu güncellemesi | Kalite ve süreç | #97-#99 birleşti; #100, #101, #102 PR'ları; eksikler PR yorumlarına yazıldı | Eksik klasör taramayı kırdı; `contracts/test` boş olduğu için CI'da yok |

### Hafta 7 (26 Ekim-1 Kasım 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 2026-10-31 | OpenCode (GLM-5.3 Flash), 4 paralel inceleme temsilcisi (aynı model); `gh` + `python3`, diff/gövde `/tmp` önbelleği | 32 açık PR'ın tek tek incelemesi (110-129, 132, 134-144); ölçüt: AGENTS.md + 11-kod-mimarisi + 05-api-design | PR bekçesi birikmişti; her PR için diff tam okunup Türkçe review yorumu hazırlanırken GitHub'a temsilcinin kendisi yazmadı (gönderi sahibi yaptı) | 23 approve, 8 yorum, 1 değişiklik iste; yorumlar PR'larda | Yorum metninde 2 kelimelik bozuk yazım sonradan görüldü; düzeltme yorumu yazılmadı |
| 2026-10-31 | OpenCode (GLM-5.3 Flash); `gh api` karşılaştırma (`ffd6d61...d2abbf7`) | #140,#135-144 birleşme sonrası durum taraması; #142 çakışma çözümü | Yeni commit'in onayı düşürmüştü; merge'in PR'ın kendi koduna dokunmadığı dosya düzeyinde doğrulandı | #142 yeniden onaylandı; 135, 141, 143, 144 birleşti | Yok |
| 2026-10-31 | OpenCode (GLM-5.3 Flash) | PR inceleme turu kaydı | İnceleme kararlarının proje içinde izlenmesi | İnceleme kararları PR yorumlarına işlendi | Kişisel kayıt alanına yönlendirme kaldırıldı; kaynak ilgili PR yorumudur |
| 2026-11-01 | Claude Code (Claude Opus 5.5); `superpowers:writing-plans`, `obsidian-cli`, `ponytail` | Proje taraması, kalan işler planı, #163-#183, dokümantasyon denetimi | Görev dağılımı ve süreç denetimi | [Kayıt](2026-11-01-gorev-dagilimi-ve-dokumantasyon-denetimi.md) | İki plan kararı kurallarla çelişti ve düzeltildi; #21 kapatma komutu izin denetimine takıldı |

### Hafta 8 (2–8 Kasım 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun / sınır |
| --- | --- | --- | --- | --- | --- |
| 2 Kasım | Claude Code (Claude); model sürümü ve skill belirtilmemiş | [Ertuğrul raporu](../ekip/raporlar/ertrlpkdmr/2026-11-02.md), veritabanı kısıtları | Eksik kuralları önce testle bulmak | CHECK kısıtları ve geçmiş geçişi testleri | Gereksiz e-posta doğrulaması reddedildi; NULL sonucu için COALESCE gerekti. |
| 2 Kasım | Claude (Claude Code); model sürümü ve skill belirtilmemiş | [Çağdaş raporu](../ekip/raporlar/cagdas3307/2026-11-02.md), sunucu bağlantıları | Uçlar, dosya dizini ve unreadOnly testleri | Sunucu bağlantıları ve dokümanlar | AI'nın UPLOAD_DIR önerisi #163'e göre FILES_DIR olarak düzeltildi. |

### Hafta 9 (9–15 Kasım 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 15 Kasım | Codex, GPT-6; skill yok | Kerem'in #204, #205 ve #206 PR'ları | E2E, CI ve demo hazırlığı | Test ve taslak belgeler | Gerçek E2E koşusu 7/8; detay ucu bekleniyor |

### Hafta 10 (16–22 Kasım 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 19 Kasım PR açılışı | Copilot SDK, mai-code-2-flash ve gpt-6-luna; skill yok | Müberra, [PR #207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207) | Python servisini gerçek çekirdekle doğrulama | PR beyanında 31 Python testi ve CSV denemesi | buildingId filtresi çekirdekte #160'ı bekliyor |

### Hafta 11 (23–29 Kasım 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
| 26 Kasım | Claude Code Opus 5.5; OpenCode GO DeepSeek V4.1 Flash; gorev-kontrol | Hüseyin Emre, [PR #251](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/251) | Teslim denetimini belgeleme | Bulgular issue'lara dağıtıldı, doküman düzeltmeleri hazırlandı | Canlıya seed yüklenip yüklenmediği doğrulanmadı |
| 29 Kasım | Codex GPT-6; gorev-kontrol | Kerem, #210 ve #211 hazırlığı | Giriş sınırı ve paralel DB fixture çakışması | Sunucu 149 test geçti; fixture çakışması testle yakalandı | Kullanıcı Git Bash’te kancalarla gönderdi; 29 Kasım gönderimi başarılıydı; 6 Aralık güncellemesinde #258 onaylanıp main’e birleşti; #257 9 Aralık’ta birleşti |
| 25-26 Kasım | OpenCode GO, DeepSeek V4.1 Flash (T3 Code görev devri) | 5 PR incelemesi (#242, #244-247), 6 denetim (#249) | Olgu toplamayı paralel yürütmek; lider yalnızca doğrulasın ve karar versin | 11 ajan raporu geldi; önemli iddialar `gh` ve `git` ile doğrulandı | Ajanlar 3 yanlış bulgu getirdi (#200, #241, #207); doğrulama olmadan gönderilmedi |
| 25 Kasım | agent-bridge `ask_opencode` | PR incelemesi | OpenCode'u Claude Code'dan çağırmak | Vazgeçildi | 5 dakikalık zaman aşımı, model 2 eşzamanlı istekle sınırlı |
| 26 Kasım | `gorev-kontrol`, `superpowers:test-driven-development` | #248 | Kontrol betiğindeki iki hatayı önce testle göstermek | Kırmızı 16/2 → yeşil 18/0 | — |

Kimi K2.7 Code: Hüseyin Emre’nin [#72](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/72) ve [#73](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/73) PR beyanlarında doğrulandı; skill adı belirtilmemiştir. Bu kullanım daha eski olduğu için H8-H11’e taşınmadı. Cursor için doğrulanmış araç kullanımı beyanı bulunamadı; Gemini model sürümü eski kayıtta yoktur.

### Hafta 12 (30 Kasım–6 Aralık 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun / sınır |
| --- | --- | --- | --- | --- | --- |
| 30 Kasım | Codex GPT-6; gorev-kontrol | Kerem, #204–#206, #257/#258 | Eski inceleme düzeltmeleri ve gerçek HTTP doğrulaması | Ayrı #216+#252+#257 ağacında 8/8; #204 Actions’ta 7/8 | Main kabulü tamamlanmadı; import os yığın hatası 10454fa ile düzeltildi. |
| 4 Aralık | Claude Code, Opus 5.5 ve Sonnet 5.5; skill yok | Yusuf, [#272](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/272) | Cihaz turu 1 | Beyana göre 10 geçti, 2 kaldı; #268–#271 açıldı | İlk yanlış sürüm turu reddedildi. Sunucu olmadan demo veriyle denendi; gerçek E2E kabulü değildir. |
| 6 Aralık | Codex GPT-6; gorev-kontrol | Kerem, #226 ve #205 düzeltmesi | README/AI kayıtlarını gerçek PR kanıtlarına bağlamak; mobil demo notlarını uygulamak | Belge revizyonu hazırlandı; #273 olarak 9 Aralık’ta birleşti | Aktif inceleme süreleri kaydedilmemiş; sayı uydurulmadı. Ajanın Bash süreci erişim hatası verdi; kancalar kullanıcı betiğinde çalıştırılacak. |

### Hafta 13 (7–13 Aralık 2026)

12 Aralık'a kadar bu hafta birleşen PR'ların beyanından; önceki haftalarda yazılan PR'lar (#204-#206, #207, #257, #258, #272, #273) tekrar yazılmadı.

| Tarih (birleşme) | Skill / araç | Nerede | Neden | Sonuç | Sorun / sınır |
| --- | --- | --- | --- | --- | --- |
| 9-11 Aralık | Claude Code, Opus 5.5 (T3 Code); `gorev-kontrol`; #274-#276 ve #281'de OpenCode GO, DeepSeek V4.1 Flash alt ajanı | Hüseyin Emre: #274-#276, #280, #281, #296, #302, #303, #306, #308, #309, #311 | Haftalık ve Sonar kayıtları, katkı raporu iskeleti, ADR/doküman kontrolleri (#300), canlı compose (#295) ve fotoğraf (#304) düzeltmeleri, mobil `API_URL` (#170) | Birleşti | #303 ve #308'de kodu alt ajan yazdı, lider doğruladı (beyana göre) |
| 9 Aralık | Claude Code, Sonnet 5.5; `gorev-kontrol` | Ertuğrul: #266, #279 | ADR-08 (#229) ve SELinux'lu Podman bind mount düzeltmesi (#167) | Birleşti | Ertuğrul'un aynı haftadaki diğer PR'larında skill yok |
| 11 Aralık | Codex GPT-6; `gorev-kontrol`, Computer Use | Kerem: #277, #288 | Güvenlik sınırları (#232) ve seed açılış geçmişi (#233); Computer Use GitHub yazma işlemleri için | Birleşti | — |
| 11 Aralık | Claude Code, Opus 5.5; skill yok | Murat: #194, #247 | Web istemcisini gerçek sunucuya bağlama (#176), README mimari ve çalıştırma (#227) | Birleşti | `gorev-kontrol` skill'i yerine `scripts/gorev-kontrol.sh` doğrudan çalıştırıldı |
| 9-12 Aralık | Skill yok | Çağdaş (Claude Code, Opus 5.5), Yusuf (Claude Code, Opus/Sonnet 5.5), Müberra (Copilot SDK, gpt-6-luna), Ertuğrul'un diğer PR'ları (Sonnet 5.5) | — | Birleşti | — |

## Planlanan

| Öğe | Amaç | Ne zaman | Durum |
| --- | --- | --- | --- |
| Proje standartları Skill'i | Git akışı, isimlendirme, doküman biçimi, test ve SonarQube kurallarını ajana vermek | Kod reposu açılınca; `writing-skills` ile yazılıp test edilecek | Yapıldı: `gorev-kontrol` (#234, PR #235). PR #235 beyanında skill olarak `writing-plans` ve `ponytail` yazıyor, `writing-skills` yok; betiğin kendi testleri `scripts/gorev-kontrol-test.sh` |
| Kod inceleme ajanı | PR'ı proje standartlarına göre denetlemek | Skill'den sonra | Kullanıldı (2026-10-24, `github-code-review` ile #97-#99 denetimi) |
| TDD, doğrulama ve inceleme Skill'leri | Kodlama aşamasında disiplin | İlk kod PR'ı | Test önce pratikte kullanıldı (raporlar). Skill adıyla beyan: `verification-before-completion` #108, #109; `superpowers:test-driven-development` #248 |

## Değerlendirilen araçlar

### Graphify (bilgi grafiği)

| | |
| --- | --- |
| Ne | Kod tabanını, dokümanları, SQL şemalarını ve yapılandırmaları sorgulanabilir bir bilgi grafiğine çeviren, Claude Code, Cursor, Codex ve Gemini CLI için Skill olarak gelen araç ([GitHub](https://github.com/Graphify-Labs/graphify)) |
| Neden ilgi çekici | LLM'lerin projeyi daha iyi ve daha az token ile anlaması; derste işlenen Graph RAG ve Knowledge Graph kavramıyla örtüşüyor |
| Neden şimdi değil | Proje henüz doküman aşamasında; graf için yeterli kod yok. Yapılandırılmış dokümanlar zaten iyi bir bağlam sağlıyor |
| Dikkat | Araç bir Skill ve kanca (PreToolUse hook) ekliyor; kaynağının güvenilirliği ve güncelliği kurulmadan önce kontrol edilmeli. Tanıtım yazılarındaki token tasarrufu iddiaları doğrulanmadı |
| Karar | Kod oluştuktan sonra ayrı bir feature branch'inde denenecek; token kullanımı ölçülüp bu dosyaya yazılacak. Benimsenirse ADR yazılır |
| Durum | Lider makinesinde skill olarak kurulu (12 Aralık kontrolü); hiçbir birleşmiş PR beyanında kullanımı yok, repoda `graphify-out/` yok. Kullanılmadı sayılır |

## Yeni hafta ekleme şablonu

```markdown
### Hafta N (GG Ay YYYY)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
```
