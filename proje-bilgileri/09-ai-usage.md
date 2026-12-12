---
title: Yapay Zeka Kullanımı
durum: Güncel
son-guncelleme: 2026-12-12
---

# Yapay Zeka Kullanımı

← [İndeks](00-index.md)

Yapay zeka çıktısı taslak kabul edilir; okunur, doğrulanır ve gerektiğinde düzeltilir. Yalnızca gerçekten kullanılanlar yazılır.

## Nerede ne tutulur

| Konu | Dosya |
| --- | --- |
| Her Skill'in ne olduğu, neden var olduğu ve projede neden kullanıldığı | [Skill kataloğu](kayitlar/skill-katalogu.md) |
| Haftalık kullanım: hangi Skill, nerede, neden, sonuç; eklentiler; değerlendirilen araçlar | [Skill, Plugin ve araç kullanım günlüğü](kayitlar/skill-ve-arac-kullanimi.md) |
| Yapay zekanın yanıldığı yerler ve düzeltmeler | [Hata kayıtları](kayitlar/hata-kayitlari.md) |
| PR başına kullanım (araç ve model, neden, skill, prompt, çıktıda neyi değiştirdiğin, token, emin olunmayan yer, geliştirme ortamı, çalıştırılan araç sürümleri) ve review notu | PR açıklaması (şablondaki "Yapay zeka kullanımı" bölümü); alanların dolu olduğunu `bash scripts/gorev-kontrol.sh pr <no>` denetler |
| Beyanın commit ve PR öncesi denetimi | [Görev adımları](ekip/gorev-adimlari.md) (adım 13); Claude Code'da repodaki `gorev-kontrol` skill'i (`.claude/skills/gorev-kontrol/`), diğer araçlarda [AGENTS.md](../AGENTS.md) 8. madde |
| Ekipteki herkesin yapay zeka aracına verilen kurallar | [AGENTS.md](../AGENTS.md) |
| Yapay zeka ile nasıl çalışıyoruz | [Başlangıç rehberi](ekip/00-baslangic-rehberi.md#5-yapay-zeka-ile-nasıl-çalışıyoruz) |

## Çalışma ilkeleri

- Yapay zekaya proje bağlamı verilir ([kapsam](01-project-scope.md#7-ölçek-ve-kısıtlar-proje-bağlamı)); ölçek ve sınırlar bilinsin, gereksiz karmaşıklık üretilmesin.
- Küçük parçalar istenir; tek seferde büyük üretim yapılmaz.
- Çıktının **özeti ve varsayımları** istenir ve önce o okunur.
- Sırlar, şifreler ve kişisel veri prompt'lara girmez.
- Hata verirken log, exception ve değerler yapıştırılır.
- Basit işler elle yazılır; yapay zeka karmaşık ve tekrarlayan işlerde kullanılır.
- Anlaşılmayan kod projeye alınmaz.
- Yapay zekanın yazdığı test ve ADR taslaktır; satır satır incelenir.
- Commit'ten önce `bash scripts/gorev-kontrol.sh staged`, PR'dan önce `bash scripts/gorev-kontrol.sh pr <no>` çalıştırılır; hata `--no-verify` ile atlatılmaz ([AGENTS.md](../AGENTS.md) 8. madde).

## Token kullanımı

Her günlük raporda o gün yapay zeka araçlarında harcanan **yaklaşık token** yazılır. Amaç maliyeti ve verimi görmek, hocaya somut veri sunmak.

- Araçta oturum/toplam token görünüyorsa o değer yazılır.
- Görünmüyorsa tahmin edilir ve **"tahmini"** olarak işaretlenir.
- Birden çok araç kullanıldıysa araç adıyla birlikte yazılır: `Claude Code ~120k`, `Copilot ~15k`.
- Sır veya kişisel veri içeren prompt'lar yazılmaz; yalnızca miktar.

## Review süresi

Yapay zekanın ürettiği işin okunup doğrulanması süre alır. Her Pull Request için ölçülür.

| PR / kişi | Üretim süresi | Aktif inceleme süresi | PR’dan doğrulanan inceleme / insan müdahalesi |
| --- | --- | --- | --- |
| [#14](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/14), Hüseyin Emre | Kaydedilmemiş | Kaydedilmemiş | 16 yerine 15 hafta ve C# yerine Dart kararı korundu. |
| [#53](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/53), Ertuğrul | Kaydedilmemiş | Kaydedilmemiş | Gereksiz bakeOrientation kaldırıldı; yön testi korundu, piksel ve yeniden kodlama boyut sınırları eklendi. |
| [#104](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/104), Hüseyin Emre | Kaydedilmemiş | Kaydedilmemiş | Hafta 4’ün eksik kayıtları uydurulmadı; kayıtlı olmayan skill adları eklenmedi. |
| [#204](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/204), Kerem | Kaydedilmemiş | Kaydedilmemiş | Son import düzeltmesi sonrası Docker/DB adımları geçti; Önceki HTTP koşusu 7/8; #216 6 Aralık’ta, #252 ve #204 9 Aralık’ta birleşti. Son incelemede geçici seri test sınırının kaldırılması ve çakışma çözümü istendi. |
| [#205](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/205), Kerem | Kaydedilmemiş | Kaydedilmemiş | 24 Kasım incelemesi ve Yusuf’un 2 Aralık mobil notları; gerçek kabul turu yapılmış sayılmadı. |
| [#206](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/206), Kerem | Kaydedilmemiş | Kaydedilmemiş | conftest bağı kaldırıldı; fotoğraf hatası code/details ile sınanıyor; sahip 200 kontrolü korunuyor. |
| [#248](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/248), Hüseyin Emre | Kaydedilmemiş | Kaydedilmemiş | Alt ajanın #207’yi yazara bağlayan yorumu reddedildi; hata denetim betiğinde bulundu. |
| [#272](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/272), Yusuf | Kaydedilmemiş | Kaydedilmemiş | Yanlış uygulama sürümündeki ilk cihaz turu sayılmadı; görev sürümü yeniden denendi. Sunuculu uçtan uca kabul değildir. |

6 Aralık taramasında bu PR’ların açıklamalarında sayısal üretim veya aktif inceleme süresi yoktu; 12 Aralık’ta birleşmiş 206 PR’ın açıklaması yeniden tarandı (`gh pr list --state merged --limit 500 --json number,body`), hiçbirinde sayısal süre yok. “Kaydedilmemiş” sıfır dakika demek değildir. PR oluşturulması ile yorum arasındaki takvim farkı aktif çalışma süresi diye sunulmadı. Görev sırasında ölçülmeyen süreler sonradan uydurulmadı; yeni raporlarda üretim ve aktif insan incelemesi ayrı sürelerle tutulmalıdır.

Araç, kişi, model ve skill eşleştirmesi [README §14](../README.md#14-yapay-zeka-kullanımı) ve [araç günlüğünde](kayitlar/skill-ve-arac-kullanimi.md) kaynaklarıyla yer alır.

## Önemli prompt'lar

| Tarih | Prompt (kısa) | Bağlam | Sonuç ve yorum |
| --- | --- | --- | --- |
| 2026-10-31 (PR incelemesi) | "Kampüs bildirim sistemindeki belirli PR'ları incele; AGENTS.md + 11-kod-mimarisi + 05-api-design ölçütleriyle diff'i tam oku; TÜRKÇE review yorumu hazırla ama GitHub'a _hiçbir şey gönderme_; sonucu her PR için ayrı dosyaya yaz (karar: onaylar/yorum/değişiklik iste + uygunluk maddeleri). Yeni dış paket ekleme, paket bağımlılık ihlali, parametresiz SQL, `default` dalı, `print`, test yokluğu, sır sızıntısı bulgularını ayrı ayrı işle." | 32 açık PR / 4 paralel temsilci; temsilciye verilen bağlam: diff'in tamamı, PR gövdesi, ölçüt dokümanları | 32 review yorumu hazırlandı; gönderiden önce insan kontrolü yapıldı; 23 approve / 8 yorum / 1 değişiklik iste. Araca güvenilen: dosya okuma + kural eşleme; gönderim elle |
| 2026-10-31 (karar doğrulama) | "Yeni commit onayı düşürünce PR'ın kendi koduna değişti mi bak: iki commit SHA arasındaki dosya farkı, PR'ın kendi dosya yolları ile compare'da değişen yolların kesişimi" | #142 conflict-merge sonrası | Kod değişmediği gözlendi, PR yeniden onaylandı; `gh api compare` ile dosya düzeyde kanıt |
