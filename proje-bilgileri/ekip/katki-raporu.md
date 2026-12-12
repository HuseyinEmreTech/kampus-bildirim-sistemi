---
title: Katkı Raporu
durum: Taslak
son-guncelleme: 2026-12-13
---

# Katkı Raporu

← [İndeks](../00-index.md) · [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md)

Her üyenin bölümünde altı alan var. **Sayısal alanlar** (modüller, PR ve commit sayısı, aktif haftalar, yapay zeka araçları, test dosyaları) 6 Aralık 2026'da GitHub geçmişinden çıkarıldı; yöntem en altta. **Kişisel alanları** ("Yapay zeka çıktısına müdahale", "Zorluklar ve çözümleri") her üye kendi cümlesiyle, kendi PR'ıyla doldurur. Lider bu alanları başkası adına yazmaz.

Sayılar 6 Aralık 2026 gecesi itibarıyladır; teslimden önce bir kez daha güncellenir.

## Özet tablo

| Kişi | `main`'e birleşen PR | Açık PR | Aktif haftalar | `main`'e eklediği test dosyası |
| --- | --- | --- | --- | --- |
| Hüseyin Emre (`HuseyinEmreTech`) | 45 (+9 PR'sız erken commit) | 2 | 1, 3, 5, 6, 7, 11, 12 | 19 |
| Ertuğrul Pekdemir (`ertrlpkdmr`) | 40 | 6 | 5, 6, 7, 8, 9, 12 | 21 |
| Yusuf Ekenel (`yusufekenel`) | 34 | 3 | 5, 6, 7, 8, 9, 11, 12 | 20 |
| Çağdaş Kemal Ağca (`Cagdas3307`) | 31 | 4 | 5, 6, 7, 8, 11, 12 | 24 |
| Murat Yaman (`yamanmurat761`) | 4 | 2 | 6, 7, 8, 11, 12 | 2 |
| Fatma Müberra Yener (`muberrayener`) | 2 | 2 | 5, 6, 7, 10, 11 | 6 |
| Emir Kerem Çakıcı (`KeremC23`) | 2 | 5 | 6, 7, 9, 11, 12 | 2 |

Depo squash-merge kullandığı için `main`'deki her commit bir PR'a karşılık gelir; kişi başı `main` commit sayısı birleşen PR sayısına eşittir. Hüseyin Emre'nin 9 commit'i, `main` koruması açılmadan önce PR'sız atıldı.

**Denge.** Birleşen PR'lar dört kişide yoğun (45 / 40 / 34 / 31), üç kişide düşük (4 / 2 / 2). Düşük olanların açık PR'ları var (toplam 9); bunlar birleşince tablo güncellenir.

## 3-24 Kasım: `main`'in boş kalması

3 Kasım 05:45 ile 24 Kasım 12:16 arasında `main`'e hiç PR birleşmedi (21 gün).

- **Neden: sınav (vize) haftaları.** Yol haritası 1 Kasım'dan itibaren haftalık hedefleri bu yüzden kaldırdı ([yol haritası](../10-ekip-ve-yol-haritasi.md#2-takvim)).
- **Çalışma durmadı, birleştirme durdu.** Bu aralıkta açık dallara 55 commit atıldı ve 14 PR açıldı (#194-#207). Ekip üyeleri inceleme istedi (ör. #200, 8 Kasım). Bu PR'lar lider incelemesini bekledi. İnceleme 24 Kasım'da yapıldı ve ilk birleşmeler o gün geldi.
- **İkinci duraklama: 26 Kasım - 6 Aralık.** Aynı neden, yani lider incelemesinin gecikmesi, 10 gün daha birleşme olmamasına yol açtı; dallarda 87 commit birikti. 6 Aralık'ta 34 açık PR incelendi ve 12'si birleşti.
- **Alınan önlem.** Açık PR'lar en geç iki gün içinde incelenir. Liderin PR'ı da bir ekip üyesinin onayıyla birleşir ([görev adımları](gorev-adimlari.md), bölüm B).

## Üye bölümleri

### Hüseyin Emre (`HuseyinEmreTech`), teknik lider

1. **Sorumlu olduğu modüller:** `packages/application`, `packages/domain`, CI ve kontrol betikleri, PR incelemesi, `proje-bilgileri/` (kayıtlar, ADR'ler, planlar).
2. **PR, commit ve aktif haftalar:** 45 birleşen PR, 9 erken commit; aktif haftalar 1, 3, 5, 6, 7, 11, 12.
3. **Yapay zeka araçları ve modeller** (PR beyanlarından): Claude Code (Opus 5/5.5, Sonnet 5/5.5), 14 PR; OpenCode, DeepSeek V4 Pro, 13 PR; OpenCode, Kimi K2.7 Code, 3 PR. 14 erken PR'da beyan yok; bunlara geriye dönük "araç doğrulanmadı" notu yazıldı.
4. **Yapay zeka çıktısına müdahale:** *(kendisi dolduracak)*
5. **Zorluklar ve çözümleri:** *(kendisi dolduracak)*
6. **Yazdığı testler:** `main`'e 19 test dosyası.

### Ertuğrul Pekdemir (`ertrlpkdmr`), backend altyapı

1. **Sorumlu olduğu modüller:** `packages/infrastructure` (PostgreSQL depoları, dosya depolama), `db/` (migration, seed), canlı ortam (`compose.prod.yaml`, Caddy).
2. **PR, commit ve aktif haftalar:** 40 birleşen PR; aktif haftalar 5, 6, 7, 8, 9, 12.
3. **Yapay zeka araçları ve modeller:** Claude Code; 4 PR'da model adı yazılı (Claude Sonnet 5.5).
4. **Yapay zeka çıktısına müdahale:** *(kendisi dolduracak)*
5. **Zorluklar ve çözümleri:** *(kendisi dolduracak)*
6. **Yazdığı testler:** `main`'e 21 test dosyası.

### Yusuf Ekenel (`yusufekenel`), mobil

1. **Sorumlu olduğu modüller:** `packages/app/lib/mobil` (öğrenci ve görevli ekranları, demo verisi), Android yapılandırması.
2. **PR, commit ve aktif haftalar:** 34 birleşen PR; aktif haftalar 5, 6, 7, 8, 9, 11, 12.
3. **Yapay zeka araçları ve modeller:** Claude Code; 25 PR'da model adı yazılı (Claude Opus 5).
4. **Yapay zeka çıktısına müdahale:**
   - Testler geçiyordu ama gerçek kullanımı görmek için uygulamanın telefonda da denenmesini istedim. Gönder düğmesinin telefonun gezinme tuşlarının altında kaldığını gördüm ve düzelttirdim ([#313](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/313)).
5. **Zorluklar ve çözümleri:**
   - PR'lar uzun süre inceleme beklediği için dallar üst üste birikti ve alttakiler birleştikçe çakışmalar çıktı. Çözüm olarak dalları güncel `main`'den yeniden kurup çakışmaları çözdük; iki tarafın testini de tuttuk ([#195](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/195)).
6. **Yazdığı testler:** `main`'e 20 test dosyası.

### Çağdaş Kemal Ağca (`Cagdas3307`), backend API

1. **Sorumlu olduğu modüller:** `packages/server` (uçlar, kimlik doğrulama, hata eşleme), `services/rapor-istatistik` (C#), API dokümanı.
2. **PR, commit ve aktif haftalar:** 39 birleşen PR (12 Aralık; tablodaki 31, 6 Aralık sayısı); aktif haftalar 5, 6, 7, 8, 11, 12.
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
2. **PR, commit ve aktif haftalar:** 4 birleşen PR, 2 açık PR; aktif haftalar 6, 7, 8, 11, 12.
3. **Yapay zeka araçları ve modeller:** Claude Code, Claude Opus 5.
4. **Yapay zeka çıktısına müdahale:** *(kendisi dolduracak)*
5. **Zorluklar ve çözümleri:** *(kendisi dolduracak)*
6. **Yazdığı testler:** `main`'e 2 test dosyası.

### Fatma Müberra Yener (`muberrayener`), web ve test

1. **Sorumlu olduğu modüller:** `services/python-report-service` (Python rapor dışa aktarma), `packages/contracts` DTO'ları (#254, açık).
2. **PR, commit ve aktif haftalar:** 2 birleşen PR, 2 açık PR; aktif haftalar 5, 6, 7, 10, 11.
3. **Yapay zeka araçları ve modeller:** GitHub Copilot (VS Code), `gpt-6-luna`.
4. **Yapay zeka çıktısına müdahale:** *(kendisi dolduracak)*
5. **Zorluklar ve çözümleri:** *(kendisi dolduracak)*
6. **Yazdığı testler:** `main`'e 6 test dosyası.

### Emir Kerem Çakıcı (`KeremC23`), test ve kalite

1. **Sorumlu olduğu modüller:** `test/e2e` (uçtan uca HTTP testleri), veritabanı test izolasyonu (#258), yapay zeka kayıtları (#273, açık).
2. **PR, commit ve aktif haftalar:** 2 birleşen PR, 5 açık PR; aktif haftalar 6, 7, 9, 11, 12.
3. **Yapay zeka araçları ve modeller:** OpenAI Codex, GPT-6 (#258); Claude, model yazılmamış (#132).
4. **Yapay zeka çıktısına müdahale:** *(kendisi dolduracak)*
5. **Zorluklar ve çözümleri:** *(kendisi dolduracak)*
6. **Yazdığı testler:** `main`'e 2 test dosyası.

## Genel değerlendirme

**ADR gerektiren kararlar:** Dart arka uç ve PostgreSQL ([ADR-01](../adr/01-dart-backend-postgresql.md)), SonarQube Cloud ([ADR-02](../adr/02-kalite-araci-sonarqube-cloud.md)), katmanlı mimari ([ADR-03](../adr/03-katmanli-mimari-ve-tek-dil.md)), çok dilli web ve servisler ([ADR-04](../adr/04-cok-dilli-web-ve-servisler.md)), demo ve canlı ortam ([ADR-06](../adr/06-demo-ve-canli-ortam.md)). Durum geçişinin SQL'de yapılması için ADR-08 incelemede (#266).

**Teknik borç** (6 Aralık):
- Mobil uygulamanın giriş noktası (`packages/app/lib/main.dart`) hâlâ yer tutucu; gerçek sunucuya bağlanma #170'te.
- Rule 06 (kampüs dışı bildirim reddi) uygulanmıyor (#164).
- `campus_contracts` boş; DTO'lar #254'te.
- SonarCloud: 3 × `dart:S107` kabul edildi, 2 × `dart:S3776` açık ([Sonar kaydı](../kayitlar/sonarqube-puanlari.md)).
- Çıkış ucu yok, CORS `*` (#232).

**Sunum planı:** Ortak sunum dokümanı yok; herkes kendi bölümünü sunar ve kendi kodunu anlatır (#225). Süre ve biçim derste hocaya sorulacak.

## Yöntem

- **PR sayıları:** `gh pr list --state merged|open --limit 500 --json author`.
- **Aktif haftalar:** PR birleşme ve commit tarihlerinin düştüğü haftalar; hafta tanımı [yol haritası](../10-ekip-ve-yol-haritasi.md).
- **Modüller:** birleşen PR'larda en çok değiştirilen klasörler.
- **Yapay zeka araçları:** birleşen PR açıklamalarındaki "Yapay zeka" beyanları. Beyanı olmayan ya da model yazılmayan PR'lar ayrıca belirtildi.
- **Test dosyaları:** `main`'e eklenen `*_test.dart`, `test_*.py`, `*.test.js`, `*Tests.cs` dosyaları. Sonradan taşınan ya da silinenler sayılmadı.
- **3-24 Kasım:** `git log --remotes` (tüm dallar) ve PR/issue yorum tarihleri.

Sayılar 6 Aralık'ta bir OpenCode alt ajanıyla (DeepSeek V4.1 Flash) çıkarıldı. PR sayıları ve yol haritası notu lider tarafından `gh` ile yeniden doğrulandı.
