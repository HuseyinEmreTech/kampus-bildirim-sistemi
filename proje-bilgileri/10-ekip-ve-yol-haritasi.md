---
title: Ekip ve 15 Haftalık Yol Haritası
durum: Onaylandı
son-guncelleme: 2026-12-22
---

# Ekip ve 15 Haftalık Yol Haritası

← [İndeks](00-index.md)

Proje ekiple ve GitHub üzerinden (branch, Pull Request) yürütülür; **herkes kendi yazdığı kodu anlatabilmeli ve kimin ne yaptığı GitHub geçmişinden görülebilmelidir.** Bu doküman ekibin nasıl çalıştığını, GitHub'da neyi nasıl kullandığını ve haftalık hedefleri tanımlar. Kod yapısı ve korumalar: [Kod mimarisi ve korumalar](11-kod-mimarisi-ve-korumalar.md). Yeni katılan biri için: [Başlangıç rehberi](ekip/00-baslangic-rehberi.md).

## 1. Ekip

**Ekip 7 kişidir.** Üye sayısı ve güncel roller için ortak kaynak bu tablodur; eski planlardaki farklı sayılar tarihsel kayıttır.

| Kişi | GitHub | Rol | Ana sorumluluk | Kişisel plan |
| --- | --- | --- | --- | --- |
| Hüseyin Emre | `HuseyinEmreTech` | Teknik lider | `domain`, `application`, `contracts`, CI, kabul testleri, PR incelemesi, mimari kararlar | [Plan](ekip/huseyinemretech.md) |
| Ertuğrul Pekdemir | `ertrlpkdmr` | Backend Infrastructure | `infrastructure` (PostgreSQL repository, dosya depolama, EXIF, migration, Docker) | [Plan](ekip/ertrlpkdmr.md) |
| Çağdaş Kemal Ağca | `Cagdas3307` | Backend API / Server | `server` (Shelf endpoint'ler, auth, hata eşleme, middleware, OpenAPI) | [Plan](ekip/cagdas3307.md) |
| Yusuf Ekenel | `yusufekenel` | Flutter Mobil (Android) | `campus_app` mobil ekranları (öğrenci + görevli), platform kanalları | [Plan](ekip/yusufekenel.md) |
| Fatma Müberra Yener | `muberrayener` | Test & QA / Python / Mobil bildirim | Test stratejisi ve otomasyon, Python rapor servisi, mobil bildirim kaynağı ve rozet/detay akışı (#219) | [Plan](ekip/muberrayener.md) |
| Emir Kerem Çakıcı | `KeremC23` | Esnek Destek / Test & Kalite | Kabul testleri yeşile çevirme, entegrasyon/E2E test, hata takibi, dokümantasyon | [Plan](ekip/emirkerem.md) |
| Murat Yaman | `yamanmurat761` | Web İstemcisi | Ayrı web istemcisi (HTML/CSS/JS), filtre/sayfalama, SQL inceleme | [Dağıtım](ekip/gorev-dagilimi-2026.md) |

Flutter Web dondurulmuştur; güncel web yüzeyi Murat’ın HTML/JS istemcisidir. Diğer üyelerin kişisel planlarındaki eski haftalık roller bu tabloya kaynak değildir; atama ve işin son durumu ilgili issue’da izlenir.

Dil ve iş dağılımı: [ADR-04](adr/04-cok-dilli-web-ve-servisler.md) ve [görev dağılımı](ekip/gorev-dagilimi-2026.md). Çekirdek Dart; web HTML/JS, Python ve C# servisleri ayrı yüzeyler.

Görevler, her iş bağımsız ilerleyebilecek ve tek PR'a sığacak büyüklükte kesildi; ilk haftalar herkes için kurulum ve ısınmadır.

## 2. Takvim

**Güncel takvim (12 Aralık 2026):** [11 Aralık lider duyurusu](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257) esas alınır: bütün kod PR’ları 15 Aralık’ta açık, 17 Aralık’ta birleşmiş; VPS provası 18 Aralık. Teslim adayı 20 Aralık, son kontrol/etiket 21–22 Aralık, adres gönderimi 22 Aralık, son teslim 23 Aralık 00:00’dır ([teslim planı](planlar/2026-11-24-teslim-plani.md)). Gecikme bir gün önce bildirilir; yeni atamaya aynı gün başlangıç yorumu yazılır.

Özellikler 6 Aralık’ta donduruldu; yalnız fix, test ve docs birleşir. Dönem 15 ders haftasıdır; sprint Pazartesi–Pazar, haftalık kapanış Pazar 23:59’dur. Her üyenin haftada en az bir PR’ının birleşmesi beklenir. İkinci sunumun tarihi/biçimi doğrulanmadı; yazılı ölçütte en fazla 25 dakika esas alınır.

### İlk haftalık planın tarihsel kaydı

Aşağıdaki eski sprint hedefleri tamamlandı iddiası değildir. Kişiye atanmış işin hedefi ve bağımlılığı güncel issue yorumundadır. **25 Aralık'ta ders olup olmadığı doğrulanmadı.**

| Hafta | Sprint | Ders | Ortak hedef |
| --- | --- | --- | --- |
| 3 | 28 Eyl - 4 Eki | 2 Eki | Ekip, repo kuralları, kurulum, ilk PR |
| 4 | 5 - 11 Eki | 9 Eki | Repo iskeleti ve CI çalışıyor; domain çekirdeği; veritabanı şeması |
| 5 | 12 - 18 Eki | 16 Eki | **Altın dilim:** "üstlen" (USR 05) uçtan uca; ilk ekran |
| 6 | 19 - 25 Eki | 23 Eki | "Çöz" (USR 06) ve çözüldü bildirimi; giriş |
| 7 | 26 Eki - 1 Kas | 30 Eki | "Bildirim aç" (USR 01): fotoğraf, konum, bina listesi |
| 8 | 2 - 8 Kas | 6 Kas | Uygulama gerçek API'ye bağlanır; yetki testleri |
| 9 | 9 - 15 Kas | 13 Kas | **1. sunum (varsayım)**; ilk SonarQube Cloud taraması |
| 10 | 16 - 22 Kas | 20 Kas | Çözüm fotoğrafı akışı, boş ve hata durumları, sayfalama |
| 11 | 23 - 29 Kas | 27 Kas | Rate limit, kalan işler, bulgular tek tek; dağıtım kararı |
| 12 | 30 Kas - 6 Ara | 4 Ara | **Özellik dondurma (Pazar 6 Ara)**; dağıtım denemesi, APK |
| 13 | 7 - 13 Ara | 11 Ara | Kapsam, ADR'lar, README, dağıtım düzeltmeleri |
| 14 | 14 - 20 Ara | 18 Ara | **Test ve prova haftası:** kod donuk, yalnızca hata düzeltme; **Pazar 20 Ara teslim adayı** |
| 15 | 21 - 27 Ara | 25 Ara | **Son teslim 23 Ara 00:00** (hoca duyurusu, 24 Kas): GitHub adresi 22 Ara Salı gönderilir; 2. sunum tarihi hoca yanıtında doğrulanmadı, yanıt bekleniyor |

Kişi kişi güncel işler [teslim duyurusunda](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257); [1 Kasım planı](planlar/2026-11-01-kalan-isler.md) geçmiş durum ve bağımlılık kaydıdır.

## 3. Öncelik

Geliştirme süresi 9 hafta (4-12). Gecikme olursa kesilecek sıra bellidir:

| Öncelik | İçerik |
| --- | --- |
| **Şart** | Giriş; fotoğraf ve konumla bildirim açma (GPS, izin yoksa bina listesi); görevli listesi; üstlen; çöz ve **sonuç fotoğrafı**; öğrenciye çözüldü bildirimi; Rule 00-07; PostgreSQL; Android demo; testler |
| **Olmalı** | Bildirimlerim ekranı, sayfalama, EXIF temizleme, rate limit, SonarQube Cloud |
| **Olursa** | 30 gün sonra fotoğraf silme, ekran cilası, Codecov |

Kural ve test hiçbir zaman kesilmez; önce "olursa" satırı kesilir. VPS ve HTTPS kurulumu liderin 11 Aralık duyurusuyla doğrulandı. Kalan sunucu sınırı ve web dağıtımı ilgili issue’larda izlenir; cihaz kabulü ayrıca yapılır.

## 4. GitHub'da ne kullanıyoruz

| Araç | Ne için | Kural |
| --- | --- | --- |
| **Issue** | Her görev bir kart | Şablonla açılır: kabul ölçütü, dokunulacak ve dokunulmayacak dosyalar, bağlı testler. Bir kişiye atanır |
| **Milestone** | Teslim işlerinin takibi | Issue’ya atanmış güncel milestone ve hedef tarih korunur; sıra `Bağımlı:` satırıyla denetlenir |
| **Etiketler** | Katman ve tür | Katman: `domain`, `application`, `contracts`, `infrastructure`, `server`, `app`, `docs`, `ci`. Tür: `feat`, `fix`, `test`, `docs`. Öncelik: `sart`, `olmali`, `olursa` |
| **Projects (Kanban)** | Haftanın durumu tek bakışta | Sütunlar: Yapılacak, Yapılıyor, İncelemede, Bitti |
| **Branch** | Her issue kendi branch'inde | Ad: `feature/<issue-no>-<kisa-ad>`, `fix/...`, `docs/...`, `test/...` |
| **Pull Request** | Tek yol `main`'e | Şablon doldurulur, `Closes #<issue-no>` yazılır; CI yeşil ve 1 onay olmadan birleşmez; squash ile birleşir |
| **CODEOWNERS** | Çekirdek koruması | `domain`, `application`, `contracts`, `test/`, `.github/`, `AGENTS.md` → @HuseyinEmreTech; `infrastructure` → @ertrlpkdmr; `server` → @Cagdas3307; `app` → @yusufekenel @muberrayener |
| **Actions (CI)** | Otomatik kontrol | Biçim, analiz, mimari test, testler |
| **Releases** | Demo APK | Hafta 12 ve 15'te APK sürüm olarak yayımlanır |

Yapılmayanlar: Wiki (dokümanlar repoda), Discussions (konuşma issue'larda ve PR'larda).

## 5. Birlikte çalışma kuralları

1. **Bir issue, bir branch, bir PR.** PR küçük tutulur (ideal 300 satırın altı, test dahil).
2. **Başkasının adına commit yok.** Herkes kendi hesabıyla commit atar; hoca GitHub geçmişinden kimin ne yaptığını görür.
3. **Düzenli katkı:** herkes payına düşen issue'ları kendi hesabından, küçük PR'larla ve dönem boyunca düzenli olarak birleştirir; iş son geceye bırakılmaz. Güncel issue hedefi izlenir; gecikme bir gün önce bildirilir. Yeni atamaya aynı gün başlangıç yorumu yazılır.
4. **Yapay zeka ile kodlama serbest, anlamadan almak yasak.** Kural seti: [AGENTS.md](../AGENTS.md); nasıl çalışılacağı: [Başlangıç rehberi](ekip/00-baslangic-rehberi.md#5-yapay-zeka-ile-nasıl-çalışıyoruz).
5. **Anlatabilme kontrolü.** İnceleyen her PR'da en az bir "bu satır neden böyle?" sorusu sorar; yazar kendi cümlesiyle cevaplar. Hoca sorduğunda herkes kendi kodunu anlatabilmelidir.
6. **Test önce.** Kural içeren görevlerde testler görevle birlikte önce kırmızı yazılır; sonra kodla yeşile çevrilir. Kabul testleri ilgili paketin `test/kabul/` klasöründedir. Testin değişmesi gerekiyorsa issue'da konuşulur.
7. **Dokunulmayacak dosyalar listesine uyulur.** Gerekirse önce issue'da sorulur.
8. **Sır yok.** Şifre, token, gerçek öğrenci verisi ve `.env` commit'e girmez.
9. **Takılınca 30 dakika kuralı.** 30 dakikadan fazla takılan, issue'ya ne denediğini yazar ve yardım ister.

## 6. Kayıt sistemi

| Kayıt | Kim yazar | Ne zaman |
| --- | --- | --- |
| PR açıklaması (şablon) | PR'ı açan | Her PR; commit başına kayıt yerine geçer |
| **Günlük rapor** (`ekip/raporlar/<kişi>/YYYY-MM-DD.md`, [şablon](Templates/gunluk-rapor.md)) | Herkes yalnızca kendi klasörüne | Çalışılan her gün; o günün PR'ıyla birlikte. Ne yaptım, ne yapamadım ve neden, plandan ne değişti, hangi tercihi neden yaptım, yapay zeka, takıldığım yer, sıradaki. Katkı raporunun kaynağı |
| Haftalık kayıt (`haftalik/`) | Hüseyin Emre | Her Pazar; birleşen PR listesinden derlenir |
| Hata, teknoloji, SonarQube, Skill kayıtları (`kayitlar/`) | İlgili PR'ın sahibi | Olduğu PR'da |
| ADR (`adr/`) | Hüseyin Emre (taslağı herkes önerebilir) | Geri dönülmesi zor kararda |

Herkes yalnızca kendi dosyasına yazdığı için kayıtlarda merge çakışması çıkmaz.

## 7. Açık sorular

| Soru | Kime | Durum |
| --- | --- | --- |
| Sunum tarihleri ve biçimi | Hoca | Doğrulanmadı; yanıt bekleniyor |
| Teslim tarihi | Hoca | Yanıtlandı (24 Kasım): son teslim 23 Aralık 2026 00:00, erişilebilir GitHub adresi paylaşılarak |
| Dart için SonarQube Cloud kabul mü ([ADR-02](adr/02-kalite-araci-sonarqube-cloud.md)) | Hoca | Uygulanıyor; hoca görüşü doğrulanmadı |
| VPS var mı | Ekip | Yanıtlandı: lider 11 Aralık’ta HTTPS kurulumunu ve uçtan uca akışı doğruladı ([duyuru](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/236#issuecomment-7633807257)) |
| Güncel görev dağılımı | Lider ve görev sahibi | Ekip tablosu ve atanmış issue’lar; eski haftalık beceri tahmini güncel atama değildir |
