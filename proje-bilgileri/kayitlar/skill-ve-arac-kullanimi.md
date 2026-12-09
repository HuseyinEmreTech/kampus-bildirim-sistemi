---
title: Skill, Plugin ve Araç Kullanım Günlüğü
durum: Güncel
son-guncelleme: 2026-12-06
---

# Skill, Plugin ve Araç Kullanım Günlüğü

← [İndeks](../00-index.md) · Ne oldukları ve neden kullanıldıkları: [Skill kataloğu](skill-katalogu.md)

Her hafta hangi Skill'in **nerede, neden** kullanıldığı ve **sonucu** burada tutulur. Yalnızca gerçekten kullanılanlar yazılır.

## Kullanılan araçlar

| Araç | Model | Ne için |
| --- | --- | --- |
| Claude Code (terminal) | Claude Sonnet 5.5, Opus 5.5 | Kod, test, doküman taslakları, inceleme |
| OpenCode (terminal) | DeepSeek V4 Pro / V4.1 Flash; GLM-5.3 Flash; Kimi K2.7 Code (#72/#73) | PR inceleme/birleştirme, doküman, Sonar teşhisi, token sayımı |
| Gemini | - | İlk sunucu iskeleti ve SonarCloud kurulumu (#19 öncesi) |
| GitHub Copilot / Copilot SDK | gpt-6-luna; mai-code-2-flash (#207) | Responsive liste ve Python CSV servisi |
| OpenAI Codex | GPT-6 | Kerem: E2E, CI, giriş ayarı, PostgreSQL fixture ayrımı; #204–#206, #257/#258 |
| Obsidian | - | Doküman vault'u |
| GitHub CLI (`gh`) | - | Repo görünürlüğü ve durumunu kontrol etme |
| Web araması (Claude Code aracı) | - | Bir aracın gerçek olup olmadığını doğrulama (Graphify) |

## Kurulu eklentiler

| Eklenti | Sürüm | Ne içerir | Projede |
| --- | --- | --- | --- |
| `obsidian-skills` | 1.0.1 | 5 Obsidian Skill'i | `obsidian-cli`, `obsidian-bases` kullanıldı |
| `superpowers` | 6.4.1 (6.3.0 eski kopya diskte) | 15 süreç Skill'i | `brainstorming` kullanıldı, `using-superpowers` otomatik |
| `ponytail` | 4.8.4 | 6 sadelik Skill'i | Otomatik "full" modda etkin |
| Ruflo (MCP sunucusu) | - | Çoklu ajan, bellek, komut aileleri | Projede kullanılmadı |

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
| 29 Kasım | Codex GPT-6; gorev-kontrol | Kerem, #210 ve #211 hazırlığı | Giriş sınırı ve paralel DB fixture çakışması | Sunucu 149 test geçti; fixture çakışması testle yakalandı | Kullanıcı Git Bash’te kancalarla gönderdi; 29 Kasım gönderimi başarılıydı; 6 Aralık güncellemesinde #258 onaylanıp main’e birleşti, #257 inceleme düzeltmesi bekliyor |
| 25-26 Kasım | OpenCode GO, DeepSeek V4.1 Flash (T3 Code görev devri) | 5 PR incelemesi (#242, #244-247), 6 denetim (#249) | Olgu toplamayı paralel yürütmek; lider yalnızca doğrulasın ve karar versin | 11 ajan raporu geldi; önemli iddialar `gh` ve `git` ile doğrulandı | Ajanlar 3 yanlış bulgu getirdi (#200, #241, #207); doğrulama olmadan gönderilmedi |
| 25 Kasım | agent-bridge `ask_opencode` | PR incelemesi | OpenCode'u Claude Code'dan çağırmak | Vazgeçildi | 5 dakikalık zaman aşımı, model 2 eşzamanlı istekle sınırlı |
| 26 Kasım | `gorev-kontrol`, `superpowers:test-driven-development` | #248 | Kontrol betiğindeki iki hatayı önce testle göstermek | Kırmızı 16/2 → yeşil 18/0 | — |

Kimi K2.7 Code: Hüseyin Emre’nin [#72](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/72) ve [#73](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/73) PR beyanlarında doğrulandı; skill adı belirtilmemiştir. Bu kullanım daha eski olduğu için H8-H11’e taşınmadı. Cursor için doğrulanmış araç kullanımı beyanı bulunamadı; Gemini model sürümü eski kayıtta yoktur.

### Hafta 12 (30 Kasım–6 Aralık 2026)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun / sınır |
| --- | --- | --- | --- | --- | --- |
| 30 Kasım | Codex GPT-6; gorev-kontrol | Kerem, #204–#206, #257/#258 | Eski inceleme düzeltmeleri ve gerçek HTTP doğrulaması | Ayrı #216+#252+#257 ağacında 8/8; #204 Actions’ta 7/8 | Main kabulü tamamlanmadı; import os yığın hatası 10454fa ile düzeltildi. |
| 4 Aralık | Claude Code, Opus 5.5 ve Sonnet 5.5; skill yok | Yusuf, [#272](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/272) | Cihaz turu 1 | Beyana göre 10 geçti, 2 kaldı; #268–#271 açıldı | İlk yanlış sürüm turu reddedildi. Sunucu olmadan demo veriyle denendi; gerçek E2E kabulü değildir. |
| 6 Aralık | Codex GPT-6; gorev-kontrol | Kerem, #226 ve #205 düzeltmesi | README/AI kayıtlarını gerçek PR kanıtlarına bağlamak; mobil demo notlarını uygulamak | Belge revizyonu hazırlandı; gönderim ve uzak CI ilgili PR’da izlenecek | Aktif inceleme süreleri kaydedilmemiş; sayı uydurulmadı. Ajanın Bash süreci erişim hatası verdi; kancalar kullanıcı betiğinde çalıştırılacak. |

## Planlanan

| Öğe | Amaç | Ne zaman | Durum |
| --- | --- | --- | --- |
| Proje standartları Skill'i | Git akışı, isimlendirme, doküman biçimi, test ve SonarQube kurallarını ajana vermek | Kod reposu açılınca; `writing-skills` ile yazılıp test edilecek | Planlandı |
| Kod inceleme ajanı | PR'ı proje standartlarına göre denetlemek | Skill'den sonra | Kullanıldı (2026-10-24, `github-code-review` ile #97-#99 denetimi) |
| TDD, doğrulama ve inceleme Skill'leri | Kodlama aşamasında disiplin | İlk kod PR'ı | Test önce pratikte kullanıldı (raporlar); skill adı kaydedilmedi |

## Değerlendirilen araçlar

### Graphify (bilgi grafiği)

| | |
| --- | --- |
| Ne | Kod tabanını, dokümanları, SQL şemalarını ve yapılandırmaları sorgulanabilir bir bilgi grafiğine çeviren, Claude Code, Cursor, Codex ve Gemini CLI için Skill olarak gelen araç ([GitHub](https://github.com/Graphify-Labs/graphify)) |
| Neden ilgi çekici | LLM'lerin projeyi daha iyi ve daha az token ile anlaması; derste işlenen Graph RAG ve Knowledge Graph kavramıyla örtüşüyor |
| Neden şimdi değil | Proje henüz doküman aşamasında; graf için yeterli kod yok. Yapılandırılmış dokümanlar zaten iyi bir bağlam sağlıyor |
| Dikkat | Araç bir Skill ve kanca (PreToolUse hook) ekliyor; kaynağının güvenilirliği ve güncelliği kurulmadan önce kontrol edilmeli. Tanıtım yazılarındaki token tasarrufu iddiaları doğrulanmadı |
| Karar | Kod oluştuktan sonra ayrı bir feature branch'inde denenecek; token kullanımı ölçülüp bu dosyaya yazılacak. Benimsenirse ADR yazılır |
| Durum | Değerlendiriliyor, kurulmadı |

## Yeni hafta ekleme şablonu

```markdown
### Hafta N (GG Ay YYYY)

| Tarih | Skill / araç | Nerede | Neden | Sonuç | Sorun |
| --- | --- | --- | --- | --- | --- |
```
