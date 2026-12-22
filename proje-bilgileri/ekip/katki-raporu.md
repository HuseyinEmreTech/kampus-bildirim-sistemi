---
title: Katkı Raporu
durum: Taslak
son-guncelleme: 2026-12-22
---

# Katkı Raporu

← [İndeks](../00-index.md) · [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md)

Her üyenin bölümünde altı alan var. **Sayısal alanlar** (modüller, PR ve commit sayısı, aktif haftalar, yapay zeka araçları, test dosyaları) 6 Aralık 2026'da GitHub geçmişinden çıkarıldı; yöntem en altta. **Kişisel alanları** ("Yapay zeka çıktısına müdahale", "Zorluklar ve çözümleri") her üye kendi cümlesiyle, kendi PR'ıyla doldurur. Lider bu alanları başkası adına yazmaz.

Sayılar 22 Aralık 2026 itibarıyla güncellendi: `main`'e birleşen PR ve açık PR sayıları `gh pr list` ile bugün doğrulandı (açık PR yalnız #406). Aktif hafta ve test dosyası sütunları eski kayıtlardan (6-16 Aralık) korunur; kişi bölümlerindeki sayım notları o nottaki tarih itibarıyla geçerlidir.

## Özet tablo

| Kişi | `main`'e birleşen PR | Açık PR | Aktif haftalar | `main`'e eklediği test dosyası |
| --- | --- | --- | --- | --- |
| Hüseyin Emre (`HuseyinEmreTech`) | 77 (+9 PR'sız erken commit) | 0 | 1, 3, 5, 6, 7, 11, 12, 13, 14, 15 | 19 |
| Ertuğrul Pekdemir (`ertrlpkdmr`) | 55 | 0 | 5, 6, 7, 8, 9, 12, 13, 14 | 21 |
| Yusuf Ekenel (`yusufekenel`) | 61 | 0 | 5, 6, 7, 8, 9, 11, 12, 13, 14, 15 | 20 |
| Çağdaş Kemal Ağca (`Cagdas3307`) | 44 | 0 | 5, 6, 7, 8, 11, 12, 13, 14, 15 | 24 |
| Murat Yaman (`yamanmurat761`) | 13 | 0 | 6, 7, 8, 11, 12, 13, 14, 15 | 3 |
| Fatma Müberra Yener (`muberrayener`) | 15 | 0 | 5, 6, 7, 10, 11, 13, 14 | 9 |
| Emir Kerem Çakıcı (`KeremC23`) | 14 | 0 | 7, 9, 11, 12, 13, 14 | 7 |

**KeremC23 sayım notu (13 Aralık 2026):** Yalnız bu satır ve aşağıdaki kişisel bölüm yeniden kontrol edildi. Diğer üyelerin satırları ve denge yorumu 6 Aralık kaydıyla korunur. #289 ve #328 main’e birleşti; güncel sonuç 11 birleşen PR / 11 main commit’i ve bu raporu taşıyan #334 hariç 0 açık PR’dır. *(22 Aralık durum notu: #334 sonradan birleşti; güncel sayım tablosunda dahildir.)* Git/PR tarihleri aktif hafta hesabının kaynağıdır; 25 Ekim tarihli günlükteki hafta 6 için aynı tarihe ait commit doğrulanmadığından Git aktivitesine eklenmedi.

**muberrayener sayım notu (16 Aralık 2026):** Yalnız bu satır ve aşağıdaki kişisel bölüm güncellendi. *(22 Aralık not: Denge yorumu ve tablo bugün güncellendi.)*

Depo squash-merge kullandığı için `main`'deki her commit bir PR'a karşılık gelir; kişi başı `main` commit sayısı birleşen PR sayısına eşittir. Hüseyin Emre'nin 9 commit'i, `main` koruması açılmadan önce PR'sız atıldı.

**Denge.** Birleşen PR'lar dört kişide yoğun (77 / 61 / 55 / 44), üç kişide düşük (15 / 14 / 13). Bugün açık tek PR #406 (Murat'ın bu raporun kendi bölümü düzeltmesi); birleşince tablo güncellenir.

## 3-24 Kasım: `main`'in boş kalması

3 Kasım 05:45 ile 24 Kasım 12:16 arasında `main`'e hiç PR birleşmedi (21 gün).

- **Neden: sınav (vize) haftaları.** Yol haritası 1 Kasım'dan itibaren haftalık hedefleri bu yüzden kaldırdı ([yol haritası](../10-ekip-ve-yol-haritasi.md#2-takvim)).
- **Çalışma durmadı, birleştirme durdu.** Bu aralıkta açık dallara 55 commit atıldı ve 14 PR açıldı (#194-#207). Ekip üyeleri inceleme istedi (ör. #200, 8 Kasım). Bu PR'lar lider incelemesini bekledi. İnceleme 24 Kasım'da yapıldı ve ilk birleşmeler o gün geldi.
- **İkinci duraklama: 26 Kasım - 6 Aralık.** Aynı neden, yani lider incelemesinin gecikmesi, 10 gün daha birleşme olmamasına yol açtı; dallarda 87 commit birikti. 6 Aralık'ta 34 açık PR incelendi ve 12'si birleşti.
- **Alınan önlem.** Açık PR'lar en geç iki gün içinde incelenir. Liderin PR'ı da bir ekip üyesinin onayıyla birleşir ([görev adımları](gorev-adimlari.md), bölüm B).

## Üye bölümleri

### Hüseyin Emre (`HuseyinEmreTech`), teknik lider

1. **Sorumlu olduğu modüller:** `packages/application`, `packages/domain`, CI ve kontrol betikleri, PR incelemesi, `proje-bilgileri/` (kayıtlar, ADR'ler, planlar).
2. **PR, commit ve aktif haftalar:** 77 birleşen PR, 9 erken commit (22 Aralık sayımı); aktif haftalar 1, 3, 5, 6, 7, 11, 12, 13, 14, 15.
3. **Yapay zeka araçları ve modeller** (PR beyanlarından): Claude Code (Opus 5/5.5, Sonnet 5/5.5), 14 PR; OpenCode, DeepSeek V4 Pro, 13 PR; OpenCode, Kimi K2.7 Code, 3 PR. 14 erken PR'da beyan yok; bunlara geriye dönük "araç doğrulanmadı" notu yazıldı.
4. **Yapay zeka çıktısına müdahale:**
   - E2E zinciri ([#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204), [#206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206), [#280](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/280)): OpenCode alt ajanı "üç PR birlikte E2E 8/8" bildirdi; PR'lar birleşince `main`'de E2E işi `NameError: name 'os' is not defined` ile kırıldı. Ajanın iddiasını birleşik ağaçta kendim koşmamıştım. Tek satırlık düzeltmeyi [#280](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/280) ile yaptım ve "alt ajanın 'birlikte geçti' iddiasını birleşik ağaçta koş, birleşmeden sonra `main` CI'ını bekle" kuralını hata kaydına yazdım.
   - `compose.prod.yaml` ([#207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207)): "main'i birleştir" commit'i `python-report-service` bloğunu `networks:` altına taşımıştı; compose dosyayı reddediyordu ve PR'daki "healthy" kanıtı birleştirmeden önceki hâle aitti. İnceleme alt ajanı şemayla doğruladı, ben YAML'ı ayrıştırarak teyit ettim; bloğu geri aldım ve `scripts/compose-prod-test.sh`'a "her servis bloğu `services:` altında" kontrolünü önce kırmızı görüp ekledim.
   - 1 Kasım kalan işler planı: Plan, fotoğrafı giriş yapmış herkese açıyor ve sunucunun contracts'a bağlanmayacağını söylüyordu; ilki Rule 01 ile, ikincisi `11-kod-mimarisi` gerekçesiyle çelişiyordu. Karar yazmadan önce kural dokümanlarını okumadığımı fark edip #166'ya sahiplik denetimi ekledim, contracts dokümanını güncelledim.
   - 22 Aralık taraması ([#408](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/408), [#409](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/409)): İki OpenCode alt ajanının bulgularını tek tek kodda doğruladım. Ajanın "yüksek" dediği bir README bulgusunu "orta" saydım. Ajanların commit'lere yazdığı yanlış `Co-Authored-By: ... <noreply@anthropic.com>` satırlarını kaldırdım, yapay zeka beyanını PR gövdesine yazdım.
5. **Zorluklar ve çözümleri:**
   - Yığın PR ve silinen base dalı: `--delete-branch` ile birleşen alt PR'ın dalı silinince ona bağlı PR'ı GitHub kendiliğinden kapattı. Bu üç kez oldu (17 Ekim #60, 1 Kasım #112 ve #114, 11 Aralık #286). Son seferde dalı eski hâline push edip #286'yı yeniden açtım, base'ini `main`'e çevirdim. Kural: birleştirmeden önce `gh pr list --base <dal>`; bağımlı PR varsa önce base `main`'e çevrilir.
   - `main`'e doğrudan push (12 Aralık, `e1434aa`): Yarım kalan bir komuttan sonra yerel depo `main`'deydi, commit'ten önce dal adına bakmadım ve lider hesabı korumayı aşabildiği için push reddedilmedi. Tek kelimelik ADR düzeltmesiydi; geri almak ikinci bir doğrudan push gerektireceği için bırakıp olayı kayda yazdım. Çözüm olarak `gorev-kontrol.sh` artık `main`'de commit'i reddediyor ([#370](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/370), [#372](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/372)).
   - İnceleme gecikmesi: 9 Aralık'taki lider PR'ları [#274](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/274)-[#276](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/276) için atanan inceleyiciden 77 saat yanıt gelmedi. Lider PR kuralına göre gerekçe yazıp `--admin` ile birleştirdim, incelemenin sonradan yapılabileceğini kayda yazdım.
6. **Yazdığı testler:** `main`'e 19 test dosyası.

### Ertuğrul Pekdemir (`ertrlpkdmr`), backend altyapı

1. **Sorumlu olduğu modüller:** `packages/infrastructure` (PostgreSQL depoları, dosya depolama), `db/` (migration, seed), canlı ortam (`compose.prod.yaml`, Caddy).
2. **PR, commit ve aktif haftalar:** 55 birleşen PR (22 Aralık sayımı); aktif haftalar 5, 6, 7, 8, 9, 12, 13, 14.
3. **Yapay zeka araçları ve modeller:** Claude Code; 4 PR'da model adı yazılı (Claude Sonnet 5.5).
4. **Yapay zeka çıktısına müdahale:**
   - Bağlantı havuzu test kapsamı ([#34](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/34)): Başta yazılan testler yalnızca gerçek veritabanına bağlı olduğu için SonarCloud yeni kod kapsamı %14,3'te kaldı ve Hüseyin değişiklik istedi. Veritabanı gerektirmeyen sahte havuzlu birim testleri (`5f15f7d`) ekleyerek kapıyı geçtim.
   - Canlı ortam güvenlik açıkları ([#203](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/203)): Canlı kurulum dosyalarında düz parolanın veritabanı günlüğüne düşmesi (`hesap-ekle.sql`), Caddy arkasında `TRUSTED_PROXIES` eksikliği ve `8080` portunun tüm ağa açık kalması Hüseyin'in incelemesinde ortaya çıktı. Yapay zekanın güvenlik varsayılanlarını eksik bıraktığı bu üç ayarı tek tek kapattım.
   - Kampüs sınırı inceleme düzeltmeleri ([#292](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/292)): İncelemede değişken adlarının `.env.example` ile uyumu, bir yorum satırı, adım kanıtındaki sayılar ve bir test dosyasının gerekçesiyle ilgili dört eksik yakalandı. Bu yorum ve belge tutarsızlıklarını tek tek kontrol edip düzelttim.
   - Fotoğraf yükleme hata yönetimi ([#262](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/262)): Bozuk gövdede `400`, yarım kalan veya takılan yüklemede `408` dönüp `finally` bloğunda yarım dosyayı silen yapıyı kurdum. Silmeyi sınayan `save_cancelled_deletesPartFile` testi PR'ımda var; Hüseyin silme adımını kaldırınca testlerin kırıldığını görerek doğruladı.
5. **Zorluklar ve çözümleri:**
   - Canlı kurulum ve Dockerfile ([#64](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/64), [#203](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/203)): En çok uğraştıran kısım `Dockerfile` içinde `sed` ile workspace satırı silmenin kırılganlığı, Caddy ile HTTPS ve alan adı yönlendirmesi ve port güvenliği oldu. `TRUSTED_PROXIES` ve port kısıtlamalarını düzelterek canlı dağıtımı oturttum.
   - SELinux açık Podman'da bind mount hatası ([#279](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/279)): SELinux etkin Podman ortamında container bağlanan dizine erişemediği için kurulum hata verdi. Sorunun SELinux etiketlemesinden kaynaklandığını bulup bind mount satırına uygun etiketi ekleyerek çözdüm.
   - Bu iki alanın metni yapay zeka yardımıyla derlendi (Claude Code, Claude Sonnet 5.5); olaylar PR ve inceleme kayıtlarıyla karşılaştırılarak doğrulandı.
6. **Yazdığı testler:** `main`'e 21 test dosyası.

### Yusuf Ekenel (`yusufekenel`), mobil

1. **Sorumlu olduğu modüller:** `packages/app/lib/mobil` (öğrenci ve görevli ekranları), Android yapılandırması.
2. **PR, commit ve aktif haftalar:** 61 birleşen PR (22 Aralık sayımı); aktif haftalar 5, 6, 7, 8, 9, 11, 12, 13, 14, 15.
3. **Yapay zeka araçları ve modeller:** Claude Code; 25 PR'da model adı yazılı (Claude Opus 5).
4. **Yapay zeka çıktısına müdahale:**
   - Testler geçiyordu ama gerçek kullanımı görmek için uygulamanın telefonda da denenmesini istedim. Gönder düğmesinin telefonun gezinme tuşlarının altında kaldığını gördüm ve düzelttirdim ([#313](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/313)).
5. **Zorluklar ve çözümleri:**
   - PR'lar uzun süre inceleme beklediği için dallar üst üste birikti ve alttakiler birleştikçe çakışmalar çıktı. Çözüm olarak dalları güncel `main`'den yeniden kurup çakışmaları çözdük; iki tarafın testini de tuttuk ([#195](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/195)).
6. **Yazdığı testler:** `main`'e 20 test dosyası.

### Çağdaş Kemal Ağca (`Cagdas3307`), backend API

1. **Sorumlu olduğu modüller:** `packages/server` (uçlar, kimlik doğrulama, hata eşleme), `services/rapor-istatistik` (C#), API dokümanı.
2. **PR, commit ve aktif haftalar:** 44 birleşen PR (22 Aralık sayımı); aktif haftalar 5, 6, 7, 8, 11, 12, 13, 14, 15.
3. **Yapay zeka araçları ve modeller:** Claude Code, 38 PR'da; #33'ün beyanında yalnız "Claude" yazıyor; model adı #216, #217 ve #218'den itibaren yazılı (Claude Opus 5.5, claude.ai uygulaması). VS Code Copilot otomatik tamamlama (#113).
4. **Yapay zeka çıktısına müdahale:**
   - README'deki komut PowerShell 7'ye göre yazıldığı için benim bilgisayarımdaki PowerShell 5.1'de çalışmayacaktı, iki sürümde de çalışan try/catch'li haliyle güncelleyip denemeyi öyle yaptık ([#284](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/284)).
   - Hüseyin testlerin sadece durum koduna baktığını, düzeltme kaldırılsa da yeşil kaldığını fark etti; ben hata mesajını da kontrol eden assertion'ları ekletip düzeltmeyi geçici olarak geri alarak kırmızıyı gördüm ([#252](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/252)).
5. **Zorluklar ve çözümleri:**
   - İki test bilgisayarımda sunucu 15 saniyede açılamadığı için zaman aşımıyla patlıyordu, git stash ile değişikliklerimi kenara alıp testleri eski kodla çalıştırarak orada da düştüğünü gösterdim ([#285](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/285)).
   - 404'ler beklediğimiz JSON yapısı yerine düz metin dönüyordu çünkü Shelf'teki Cascade, bir uç 404 dönünce isteği sonraki router'a geçiriyordu; shouldCascade ile yalnızca 'yol bulunamadı' durumunda geçmesini sağlayarak düzelttim ([#252](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/252)).
6. **Yazdığı testler:** `main`'e 24 test dosyası.

### Murat Yaman (`yamanmurat761`), web istemcisi

1. **Sorumlu olduğu modüller:** `web/` (HTML/CSS/JS istemcisi), sunucu tarafı alan denetimi (#242), SQL incelemesi (#186).
2. **PR, commit ve aktif haftalar:** 13 birleşen PR (#99, #128, #186, #194, #242, #247, #341, #365, #366, #367, #371, #374, #402; 22 Aralık sayımı, bu raporu güncelleyen #406 hariç), açık PR yok; aktif haftalar 6, 7, 8, 11, 12, 13, 14, 15.
3. **Yapay zeka araçları ve modeller:** Claude Code, Claude Opus 5.5.
4. **Yapay zeka çıktısına müdahale:** Kodu büyük ölçüde Claude Code yazdı. Sonucu kendim denedim: [#371](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/371)'deki yeni arayüzü önizlemede açıp liste, detay ve durum geçmişine baktım. "Bu koddaki her satırı hocaya anlatabilirim" kutusunu her PR'da kendim işaretledim ([#341](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/341), [#365](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/365), [#366](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/366), [#367](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/367), [#371](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/371), [#374](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/374), [#402](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/402)). [#341](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/341)'de hocanın üç sorusunu yapay zekaya bırakmadım, kendi seçimlerimle cevapladım.
5. **Zorluklar ve çözümleri:**
   - **Ekibe sonradan katılmak:** Ekip 6 kişiyken eklendim (#95). Bana ayrı bir alan olarak web istemcisi (`web/`) verildi; böylece başkalarının koduna dokunmadan başlayabildim ([#99](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/99)).
   - **Kodu anlamak:** JS'yi ve projenin yapısını anlamakta zorlandım. Yapay zekadan kararları seçenekli sorular olarak istedim ve seçimi ben yaptım ([#365](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/365)'teki Referrer-Policy ve CSP seçimleri). Sunuma kadar kendi dosyalarımı (`web/js/reports.js`, `web/css/style.css`) tekrar okuyacağım.
6. **Yazdığı testler:** `main`'e 3 test dosyası (`web/tests/api.test.js`, `web/tests/reports.test.js`, `web/tests/style.test.js`).

### Fatma Müberra Yener (`muberrayener`), web ve test

1. **Sorumlu olduğu modüller:** `services/python-report-service` (Python rapor dışa aktarma), `packages/contracts` DTO'ları ([#254](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/254)), web bildirim listesi, mobil bildirim ekranı, CI ve kontrol betikleri, canlı kurulum dosyaları.
2. **PR, commit ve aktif haftalar** (22 Aralık sayımı): 15 birleşen PR (#74, #129, #207, #254, #290, #348, #354, #360, #364, #372, #373, #381, #382, #384, #385), 0 açık PR; aktif haftalar 5, 6, 7, 10, 11, 13, 14.
3. **Yapay zeka araçları ve modeller:** GitHub Copilot / Copilot SDK (VS Code); `gpt-6-luna`, `mai-code-2-flash`, `hawk-redtail`.
4. **Yapay zeka çıktısına müdahale:**
   - Python servisini Caddy arkasına alırken yapılandırma testten önce değiştirilmişti. Değişiklikleri geri alıp önce kırmızı testi ekledim, sonra yeşile çevirdim. Compose'u çalıştırınca çıkan Caddy-sunucu IP çakışması için de sunucuya ayrı IP verip regresyon testi ekledim ([#290](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/290)).
   - Python servisinin testleri sahte yanıtlarla geçiyordu, ama gerçek çekirdekle denediğimde CSV `502` verdi: servis `location.place` bekliyor, çekirdek düz `place` gönderiyordu. Eşlemeyi gerçek yanıta göre düzeltip regresyon testi ekledim ([#207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207)).
5. **Zorluklar ve çözümleri:**
   - DTO'larda `place` alanını zorunlu tanımlamıştım. İncelemede, bina üzerinden açılan bildirimde sunucunun `null` gönderdiği ve DTO'nun o öğeyi okuyamadığı ortaya çıktı. Alanı `String?` yaptım ([#254](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/254)).
   - Windows'ta CRLF satır sonları yüzünden Bash betikleri WSL'de sözdizimi hatası verdi. Kontrolleri Git Bash ile çalıştırdım ([#372](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/372)).
   - `main`'i dala birleştirince Git, çakışma göstermeden `compose.prod.yaml`'daki servis bloğunu `networks:` altına kaydırdı. Hatayı inceleme yakaladı, düzeltmeyi Hüseyin yaptı. Birleştirmeden sonra dosyanın yapısını ayrıca kontrol etmek gerektiğini öğrendim ([#207](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/207)).
   - Bu iki alanın metni yapay zeka yardımıyla (Claude Code, Claude Sonnet 5.5) PR ve günlük kayıtlarından derlendi.
6. **Yazdığı testler:** `main`'e 9 test dosyası.

### Emir Kerem Çakıcı (`KeremC23`), test ve kalite

**Güncelleme: 13 Aralık 2026.** Sayım tabanı `main` @ `87ec893`; #289 ve #328’in birleşmesi sayımlara işlendi. Bu raporu taşıyan #334 ayrı tutuldu. Metin, PR ve günlük kayıtlarından Codex yardımıyla derlendi.

1. **Sorumlu olduğu modüller:** `test/e2e` HTTP kabul testleri ([#132](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/132), [#206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206)), PostgreSQL/sunucu ile CI ([#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204)), paralel veritabanı testlerinin izolasyonu ([#258](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/258)), giriş sınırı ayarı ([#257](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/257)), güvenlik/çıkış/CORS ve Python hata biçimi ([#277](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/277)), seed açılış geçmişi ([#288](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/288)) ve AI kayıtları ([#273](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/273)). Demo/kabul belgesi taslağı [#205](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/205) ile birleşti; gerçek cihaz kabulü ayrı görevdir. Dinamik port [#289](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/289) ve belge tutarlılığı [#328](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/328) main’e birleşti.
2. **PR, commit ve aktif haftalar:** Sayım tabanında **11 birleşen PR / 11 main commit’i**: #132, #204, #205, #206, #257, #258, #273, #277, #288, #289, #328. **0 açık PR** (bu katkı raporu PR’ı #334 hariç). Git/PR tarihlerine göre aktif haftalar **7, 9, 11, 12, 13**. Hafta 6, 25 Ekim tarihli günlükte yazılı; o tarihe ait commit doğrulanmadığı için bu Git sayımına katılmadı. Dal commit’leri squash ile birleşen PR sayısına eklenmedi.
3. **Yapay zeka araçları ve modeller:** E2E iskeleti için Claude / Sonnet 5.5 kaydı [25 Ekim günlüğünde](raporlar/KeremC23/2026-10-25.md) ve [#132](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/132)’de var; Claude arayüzünün adı kaydedilmemiş. Sonraki test, CI, güvenlik ve belge çalışmalarında **OpenAI Codex / GPT-6** kullandım ([#258](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/258), [#277](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/277), [#289](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/289)). AI geliştirme/test/belge hazırlama aracı olarak kullanıldı; ürünün içine AI özelliği eklenmedi. 29–30 Kasım ve sonraki düzeltmelerde `gorev-kontrol` iş akışı, GitHub yazımında Computer Use kullanıldı. Ayrı token ve aktif insan inceleme süreleri ölçülmedi.
4. **Yapay zeka çıktısına müdahale:** Kod ve belgeleri hazırlarken Codex desteği aldım. Örnekleri PR geçmişindeki gerçek revizyonlardan veriyorum:
   - [#258](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/258)’de şema ve repository testlerinin ortak UUID kullanması paralel koşuda çakışıyordu. Fixture kimlikleri ayrıldı ve aynı kimliğin tekrar kullanılmasını yakalayan regresyon testi eklendi. CI’daki geçici seri çalışma sınırı da [#204’ün devamında](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204#issuecomment-7463540823) kaldırıldı.
   - [#289](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/289)’da beş ayrı sunucu açan PORT kontrolü inceleme sonrası saf yapılandırma fonksiyonuna taşındı; tek gerçek hatalı başlangıç testi korundu. JSON olmayan günlük satırı için önce kırmızı test eklendi, ardından okuyucu düzeltildi. İlk çözümle son çözüm arasındaki fark [inceleme yanıtında](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/289#issuecomment-7658709244) kayıtlı.
   Bu değişiklikler AI desteğiyle üretildi. Kişisel olarak elle yaptığım kod müdahalesini veya bağımsız insan incelemesini ayrıca ölçen bir kayıt tutmadım; böyle bir kayıt varmış gibi anlatmıyorum.
5. **Zorluklar ve çözümleri:** Bu bölümde E2E/CI çalışmasını öne çıkarıyorum; birkaç sorun birbirine bağlanmıştı. İlk iskelette sunucu yokken testler atlanabiliyor, eksik uçlar için `xfail` bulunuyordu. [#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204) PostgreSQL, sıralı migration, seed, Docker sunucusu ve `/health` bekleme adımlarını CI’a ekledi. `E2E_ZORUNLU=1` ile kapalı sunucu hata oluyor; kapalı port kontrolü bunu ayrıca doğruluyor. [#206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206) eski `xfail` işaretlerini kaldırdı. Bir aşamada sonuç 7 geçti/1 kaldı: sahip için beklenen 200 yerine 404 geliyordu. Bu, [30 Kasım kaydında](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204#issuecomment-7263009641) açık; #216/#252 bağımlılıkları birleşince aynı kabul 8/8 geçti. Başka yazara ait eksik endpoint, kendi CI düzeltmemmiş gibi gösterilmedi. Sonraki sabit 8080 çakışması da #289’da `PORT=0` ve bağlı gerçek portu okuyarak çözüldü; bu takip #289 ile main’e birleşti. Geçen takvim süresi için ölçülmüş kişisel çalışma saati vermiyorum.
6. **Yazdığı testler:** Açtığım birleşmiş PR’larla, sayım tabanındaki main’e **7 yeni test dosyası** eklendi; kaynakları: [fixture_isolation_test.dart](../../packages/infrastructure/test/database/fixture_isolation_test.dart), [session_logout_test.dart](../../packages/infrastructure/test/repository/session_logout_test.dart), [cors_middleware_test.dart](../../packages/server/test/middleware/cors_middleware_test.dart), [login_limit_config_test.dart](../../packages/server/test/middleware/login_limit_config_test.dart), [security_hardening_test.dart](../../packages/server/test/security_hardening_test.dart), [test_error_envelope.py](../../services/python-report-service/tests/test_error_envelope.py), [test_bildirim_akisi.py](../../test/e2e/test_bildirim_akisi.py). Sayım PR yazarlığı ve main’de kalan eklenmiş dosyalar üzerindendir. Mevcut dosyalara eklenen senaryolar bu dosya sayısını artırmaz. #289, mevcut login_limit_config_test.dart dosyasına senaryo eklediği için yeni test dosyası sayısını artırmadı; #334 henüz birleşmediğinden birleşmiş katkı sayımına katılmadı.

## Genel değerlendirme

**ADR gerektiren kararlar:** Dart arka uç ve PostgreSQL ([ADR-01](../adr/01-dart-backend-postgresql.md)), SonarQube Cloud ([ADR-02](../adr/02-kalite-araci-sonarqube-cloud.md)), katmanlı mimari ([ADR-03](../adr/03-katmanli-mimari-ve-tek-dil.md)), çok dilli web ve servisler ([ADR-04](../adr/04-cok-dilli-web-ve-servisler.md)), demo ve canlı ortam ([ADR-06](../adr/06-demo-ve-canli-ortam.md)). Durum geçişinin SQL'de yapılması ADR-08 ile kabul edildi ([#266](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/266) 9 Aralık'ta birleşti).

**Teknik borç** (22 Aralık güncellemesi):
- `campus_contracts` bağlama 14 Aralık'ta hâlâ açıktı; app ve sunucu DTO'lara #305 kapsamında bağlandı (PR #388, 21 Aralık; [ADR-09](../adr/09-campus-contracts-teslim-sonrasi.md) kararı tarihseldir).
- SonarCloud: 3 × `dart:S107` kabul edilmişti; #405 ile parametreler değer nesnelerinde toplanarak kapatıldı (21 Aralık). `css:S4666` #402 ve #407 ile çözüldü (21 Aralık; [Sonar kaydı](../kayitlar/sonarqube-puanlari.md)).
- 6 Aralık'tan beri kapananlar: mobilin gerçek sunucuya bağlanması (#170), Rule 06 kampüs dışı bildirim reddi (#164, #292), 2 × `dart:S3776` (#323), çıkış ucu ve CORS sertleştirmesi (#232).

**Sunum planı:** Ortak sunum dokümanı yok; herkes kendi bölümünü sunar ve kendi kodunu anlatır (#225, kapsam değişerek kapandı). Süre ve biçimle hoca yanıtı geldi mi: doğrulanmadı.

## Yöntem

- **PR sayıları:** `gh pr list --state merged|open --limit 500 --json author`.
- **Aktif haftalar:** PR birleşme ve commit tarihlerinin düştüğü haftalar; hafta tanımı [yol haritası](../10-ekip-ve-yol-haritasi.md).
- **Modüller:** birleşen PR'larda en çok değiştirilen klasörler.
- **Yapay zeka araçları:** birleşen PR açıklamalarındaki "Yapay zeka" beyanları. Beyanı olmayan ya da model yazılmayan PR'lar ayrıca belirtildi.
- **Test dosyaları:** `main`'e eklenen `*_test.dart`, `test_*.py`, `*.test.js`, `*Tests.cs` dosyaları. Sonradan taşınan ya da silinenler sayılmadı.
- **3-24 Kasım:** `git log --remotes` (tüm dallar) ve PR/issue yorum tarihleri.

Sayılar 6 Aralık'ta bir OpenCode alt ajanıyla (DeepSeek V4.1 Flash) çıkarıldı. PR sayıları ve yol haritası notu lider tarafından `gh` ile yeniden doğrulandı.
