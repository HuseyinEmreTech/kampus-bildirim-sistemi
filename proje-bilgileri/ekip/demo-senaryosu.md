---
title: Demo senaryosu ve elle kabul turu
durum: Taslak
son-guncelleme: 2026-12-19
---

# Demo senaryosu ve elle kabul turu

← [İndeks](../00-index.md) · [Kullanıcı hikayeleri](../04-user-stories.md) · [Test rehberi](test-rehberi.md)

[#181](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/181) için 10 dakikalık demo senaryosu ve USR 01–07 elle kabul turu. Web ve mobil için otomatik arayüz E2E testi yazılmaz; bu tur onun yerini tutar. Bağımlılıklar olan [#174](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/174) (mobil APK) ve [#177](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/177) (web görevli akışı) birleşti; mobil cihaz turu ayrıca [#238](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/238) kaydında izlenir.

**Durum: kısmi tur 19 Aralık 2026'da yapıldı.** Canlı VPS'te bir öğrenci ve bir görevli hesabıyla, tek Android cihaz (Samsung A35) ve web tarayıcı kullanıldı. Tabloda yalnızca gözlenen sonuçlar yazılıdır; ikinci öğrenci ve ikinci görevli hesabı elde olmadığı için bu hesaplara bağlı satırlar ile 5 MB denemesi canlıda yapılamadı; bu satırlar yerel yedekte HTTP ile sınandı ve satırlarda öyle işaretlidir. Yedek ekran kaydı alındı (Kerem bildirdi, 19 Aralık 2026); kayıtlar repoya eklenmez, kaydın içeriği ve kişisel veri içermediği bu belgede doğrulanmadı.

## Ortamlar

| Ortam | Adres | Ne için | Veri |
| --- | --- | --- | --- |
| Canlı VPS | `https://194-62-52-90.sslip.io` | Sunum ve elle kabul turu. Android APK bu adrese bağlanır; web aynı adresten açılır. | Demo seed'i **yüklenmez**; hesaplar [hesap betiğiyle](../../db/hesap/hesap-ekle.sql) açılır, parolalar repoda yoktur. Hazır bildirim yoktur, bildirimler akışta o anda açılır. |
| Yerel ağ yedeği | `http://<bilgisayarın-ip>:8080` | VPS'e erişilemezse yedek. | [`001_ornek.sql`](../../db/seed/001_ornek.sql) ve [`002_demo.sql`](../../db/seed/002_demo.sql) sahte verisi; trafik HTTPS'siz gider, gerçek kişi verisi girilmez. |

- Canlı ortamın kurulumu ve hesap açma: [README](../../README.md) ("Canlıda hesap açmak" ve "VPS'e ilk kurulum" bölümleri) ve [ADR-06](../adr/06-demo-ve-canli-ortam.md). Seed canlıya yanlışlıkla yüklenirse demo hesapları hemen silinir ya da parolaları değiştirilir.
- Yerel yedeğin kurulumu: [test rehberi](test-rehberi.md#3-sunucu-ve-demo-verisi). Kurulum ayrı proje adıyla yapılır; canlı veritabanına dokunulmaz.
- Canlıda demo verisi bilerek yoktur ([ADR-06](../adr/06-demo-ve-canli-ortam.md)): seed parolası açık repoda yazılı olduğu için herkese açık sunucuda kullanılmaz. Sonuç olarak canlı demoda liste boş başlar ve ilk bildirim akışta açılır.

## Hazırlık

### Hesaplar

Parolalar ve giriş bilgileri bu belgeye, GitHub'a ve ekran kaydına yazılmaz; ekip içinde özelden iletilir.

| Gereken hesap | Hangi hikaye için | Durum |
| --- | --- | --- |
| Öğrenci 1 | USR 01, 02, 03, 07 | VPS'te açıldı; bilgileri Yusuf'a özelden iletildi ([#181 yorumu](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/181), [#238](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/238)). Turda onunla koordine kullanılacak. |
| Öğrenci 2 | USR 02 (başkasının bildirimini görememe) | Canlıda açıldı (lider, [#181](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/181) yorumu); giriş bilgileri GitHub'a yazılmadan özelden iletilecek. Elime geçtiği doğrulanmadı. |
| Görevli 1 | USR 04, 05, 06 | VPS'te açıldı; bilgileri Yusuf'a özelden iletildi. |
| Görevli 2 | USR 05 (ikinci istek 409), USR 06 (başkasının işini çözememe) | Canlıda açıldı (lider, #181 yorumu); giriş bilgileri özelden iletilecek. Elime geçtiği doğrulanmadı. |

Yerel yedekte seed hesapları kullanılır: öğrenciler `mehmet@ornek.edu`, `ayse@ornek.edu`; görevliler `zeynep@ornek.edu`, `ali@ornek.edu`. `002_demo.sql` üç öğrenci (`elif@`, `burak@`, `selin@ornek.edu`) ve bir görevli (`hakan@ornek.edu`) ekler. Ortak parola yalnızca yerel demo içindir ve test rehberinde yazılıdır; **canlıda kullanılmaz**.

Varsayılan giriş sınırı IP başına dakikada beştir. Dört hesapla girişten sonra yanlış bir parola da sınırı doldurur; giriş hatası ya da `429` gelirse yeniden denemeden önce bir dakika bekle.

### Cihazlar ve roller

- Öğrenci akışı Android telefonda, görevli akışı web tarayıcıda gösterilir. İkinci öğrenci ve ikinci görevli için ayrı tarayıcı sekmesi ya da ayrı pencere kullanılır; web oturumu sekmeye özel `sessionStorage` içinde tutulur.
- Android cihaz [#238](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/238) kaydına göre Yusuf'tadır. Turda kullanılacak cihazın sahibi, modeli ve Android sürümü belli olunca tabloya yazılır; **şu an doğrulanmadı**.
- Kim neyi gösterir (plan): Kerem akışı yönetir ve ekran kaydını tutar, Murat web görevli ekranını kullanır, Yusuf Android'i. Roller tur öncesinde ekiple teyit edilir.
- Android APK canlıya bağlanır: sürümün [Releases](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/releases) sayfasındaki `campus-report-<sürüm>.apk` dosyası ya da `flutter run --dart-define=API_URL=https://194-62-52-90.sslip.io` ([README](../../README.md)). Yayın (release) APK'sı açık metin HTTP'ye bağlanmaz. Yerel ağ yedeği için telefonda düz `http://` kullanımı **doğrulanmadı ve büyük olasılıkla çalışmaz**: `flutter build apk --debug --dart-define=API_URL=http://<bilgisayarın-ip>:8080` önerilebilir, ama `packages/app/android/app/src/debug/AndroidManifest.xml` yalnız `INTERNET` iznini verir; `usesCleartextTraffic` ya da ağ güvenlik yapılandırması yoktur ve Android 9 ve üstü varsayılan olarak düz HTTP'yi debug sürümde de engeller. VPS provasında bu da denenir. Çalışmazsa yedek olarak telefon yerine emülatör (`http://10.0.2.2:8080`) ya da yalnız web ile yerel ağ demosu yazılır.

### Sahte veri ve fotoğraf

- Bildirim ve çözüm için kişi içermeyen, düz renkli iki sahte görsel telefona önceden kopyalanır. Gerçek fotoğraf, yüz ya da kişisel eşya kullanılmaz. Görseller repoya eklenmez.
- Açıklama metinleri sahtedir (ör. `Demo: koridor lambası yanmıyor`).
- Ekran kaydına kişisel bilgi, parola ya da erişim anahtarı girmez.
- Canlıya yazılan test bildirimleri tur bitince lider ve Yusuf'la konuşularak temizlenir; yerel yedekte veri zaten sahtedir.

### Bilinen risk: kampüs sınırı

Sunucu kampüs sınırının dışındaki koordinatla açılan bildirimi reddeder (`422`). Sınır ortama göre farklıdır:

- **Canlı VPS:** Lider 16 Aralık'ta sınırı İskenderun geneline genişletti (değer canlıdaki `.env`'dedir, repoda yoktur). İskenderun içindeki her nokta kabul edilir. USR 01-f'yi canlıda denemek için konumun **İskenderun dışında** olması gerekir (ör. Antakya ya da Adana); kampüs içi ama binadan uzak bir nokta `422` vermez.
- **Yerel ağ yedeği:** [`.env.example`](../../.env.example)'daki küçük örnek dikdörtgen geçerlidir; kampüs dışı nokta kolayca bulunur.

Beklenmedik `422` gelirse satıra hangi ortamda ve hangi konumda olduğu yazılır.

## 10 dakikalık akış (canlı VPS)

| Süre | Kim ve nerede | Adım ve beklenen sonuç |
| --- | --- | --- |
| 0:00–1:00 | Android, Öğrenci 1 | Giriş yapar (USR 07), öğrenci ekranını ve boş **Bildirimlerim** listesini ("henüz bildirim yok") gösterir. |
| 1:00–3:00 | Android, Öğrenci 1 | Konum iznini reddeder, bina listesinden B Blok'u seçer, sahte fotoğraf ve `Demo: koridor lambası yanmıyor` açıklamasıyla bildirim açar (USR 01). **Bildirimlerim**'de bildirim `Yeni` görünür (USR 02). |
| 3:00–5:00 | Web, Görevli 1 | Giriş yapar, Arıza ve Yeni filtreleriyle bildirimi bulur, üstlenir (USR 04, 05). Ayrı sekmede Görevli 2 aynı bildirimi üstlenmeyi dener; `409` ile reddedilir. |
| 5:00–7:00 | Web, Görevli 1 | Sahte sonuç fotoğrafı ve notla bildirimi çözer (USR 06). Kartın durumu `Çözüldü` olur. |
| 7:00–9:00 | Android, Öğrenci 1 | Listede yeni durumu ve okunmamış rozetini gösterir. Detayı açıp sonuç fotoğrafını ve notu gösterir, bildirimi okundu işaretler (USR 03). |
| 9:00–10:00 | Kerem ve Murat | Demo akışını toparlar, soruya geçer. Bağlantı kesildiyse aynı adımdan yedek kaydı oynatır. |

Yerel ağ yedeğinde aynı akış sürer; fark, `002_demo.sql` yüklüyse listede hazır bildirimlerin görünmesidir ve hesaplar yukarıdaki seed hesaplarıdır. Hocanın sorabileceği "Bağlantı koparsa ne yaparsınız?" sorusunun cevabı bu belgedeki yedek kayıt ve yerel ağ yedeğidir.

## Yedek ekran kaydı

1. Prova öncesi Android ve tarayıcıda rahatsız etmeyin modunu aç. Yalnızca demo uygulamasını ve demo tarayıcı penceresini kaydet.
2. Tam akışı bir kez kaydet. İstemciler ayrı kaydedilirse dosyaları akış sırasıyla `01-ogrenci.mp4`, `02-gorevli.mp4`, `03-sonuc.mp4` diye adlandır.
3. Kayıtların sesini, okunabilirliğini ve kişisel veri (parola, e-posta, anahtar) içermediğini oynatarak kontrol et.
4. Bir kopyayı çevrimdışı açmayı dene ve sunum günü erişilebilir tut. Kayıtlar repoya eklenmez.

## Elle kabul turu

Her satıra tarih, cihaz/model ve sürüm (Android sürümü, APK sürümü ya da tarayıcı), geçti/kaldı sonucu ve varsa kanıt yazılır. Yalnızca gözlenen sonuç yazılır; gözlenmeyen satır **Doğrulanmadı** kalır. Kalan her gözlem için ayrı GitHub issue'su açılır ve bağlantısı satıra eklenir.

| Kod | Kontrol | İstemci | Tarih | Cihaz ve sürüm | Sonuç / issue |
| --- | --- | --- | --- | --- | --- |
| USR 01-a | İzinli GPS ile kampüs içi bildirim açılır, `Yeni` olur | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti (kullanıcı bildirdi): GPS ile kampüs içi bildirim açıldı. Gönderim sırasındaki konum ve yöntem (gerçek GPS ya da sahte konum) kaydedilmedi. |
| USR 01-b | Konum izni reddedilince bina listesi açılır, seçilen bina kullanılır | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: izin reddedilince bina listesi açıldı. |
| USR 01-c | İzin yok ve bina seçilmemişse gönderilemez, neden söylenir | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: bina seçilmeden gönderilmedi; uyarı "konumunuzu alın ya da bina seçin". |
| USR 01-d | Eksik fotoğrafta anlaşılır hata döner | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: fotoğrafsız gönderilmedi; uyarı kategori ve fotoğraf eksikliğini söyledi. |
| USR 01-e | 5 MB üstü fotoğraf reddedilir (yöntem aşağıda) | HTTP (yerel yedek) | 2026-12-19 | Yerel demo (`campus-demo`, 127.0.0.1:8081, seed `001_ornek.sql`), Python `requests` betiği; arayüz ve cihaz kullanılmadı | Geçti (yerel yedek, HTTP): 5.244.998 baytlık dosya `400 VALIDATION_ERROR`, "Fotoğraf 5 MB'ı geçemez.", `details: photo`. Canlıda denenmedi. |
| USR 01-f | Kampüs dışı GPS konumu reddedilir, `422` ve uygulamada hata mesajı (yöntem aşağıda) | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: konum İstanbul'dayken uygulama "konum kampüs dışında" dedi, gönderim reddedildi. HTTP `422` doğrudan görülmedi. |
| USR 02-a | Listede Yeni, Üstlenildi ve Çözüldü durumları görünür | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: Yeni, Üstlenildi ve Çözüldü durumları listede görüldü. |
| USR 02-b | Hiç bildirim yokken "henüz bildirim yok" görünür | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: "henüz bildirim yok" göründü. |
| USR 02-c | Öğrenci 2, Öğrenci 1'in bildirimini göremez | HTTP (yerel yedek) | 2026-12-19 | Yerel demo (`campus-demo`, 127.0.0.1:8081, seed `001_ornek.sql`), Python `requests` betiği; arayüz ve cihaz kullanılmadı | Geçti (yerel yedek, HTTP): ikinci öğrencinin başkasının bildirimi detayı `404 NOT_FOUND` döndü. Liste yanıtı hata verdiği için liste kontrolü kanıt sayılmadı. Canlıda ve Android'de denenmedi. |
| USR 03-a | Çözülünce "çözüldü" haberi ve okunmamış rozet görünür | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: "çözüldü" haberi geldi, rozet Bildirimler simgesinin üstünde göründü. İlk denemede rozet fark edilmedi, sonra görüldü; uygulama açıkken canlı yenilenip yenilenmediği ayrıca denenmedi. |
| USR 03-b | Detayda sonuç fotoğrafı ve görevlinin notu görünür | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: detayda sonuç fotoğrafı ve not göründü. |
| USR 03-c | Haber yalnızca sorunu açan öğrenciye gider | HTTP (yerel yedek) | 2026-12-19 | Yerel demo (`campus-demo`, 127.0.0.1:8081, seed `001_ornek.sql`), Python `requests` betiği; arayüz ve cihaz kullanılmadı | Geçti (yerel yedek, HTTP): çözüm sonrası haber yalnız bildirimi açan öğrencide göründü (1), diğer öğrencide yok (0). Canlıda ve Android'de denenmedi. |
| USR 03-d | Bildirim okundu işaretlenir, rozet düşer | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: okundu yapılınca rozet düştü. |
| USR 03-e | Hiç bildirim yokken boş durum görünür | Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: haberler ekranında boş durum görüldü. |
| USR 04-a | Görevli yeni bildirimleri sayfalı görür | Web | 2026-12-19 | Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: bildirim listede göründü. Sayfalama birden çok sayfa verisiyle denenmedi. |
| USR 04-b | Kategori ve duruma göre filtre çalışır | Web | 2026-12-19 | Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: kategori ve durum filtreleri çalıştı. |
| USR 04-c | Görevli kendi üstlendiklerini ayrıca listeler | Web | — | — | Kapsam dışı: USR 04 "kendi üstlendiklerim" listesi istemiyor ve uygulamada yok; tablodan eklenen fazla bir maddeydi, kaldı sayılmaz. |
| USR 04-d | Bildirim yokken boş liste ve açıklayıcı mesaj görünür | Web | 2026-12-19 | Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: sonuçsuz filtrede "bu filtreye uyan bildirim yok" göründü. |
| USR 05-a | Görevli 1 üstlenir, durum `Üstlenildi` olur, öğrenci görür | Web ve Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS; Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: üstlenince durum `Üstlenildi` oldu, öğrenci ekranında da göründü. |
| USR 05-b | Görevli 2'nin ikinci isteği `409` ile reddedilir | HTTP (yerel yedek) | 2026-12-19 | Yerel demo (`campus-demo`, 127.0.0.1:8081, seed `001_ornek.sql`), Python `requests` betiği; arayüz ve cihaz kullanılmadı | Geçti (yerel yedek, HTTP): ikinci görevlinin üstlenme isteği `409 CONFLICT`. Canlıda ve web arayüzünde denenmedi. |
| USR 06-a | Sonuç fotoğrafı olmadan çözüm reddedilir, neden söylenir | Web | 2026-12-19 | Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: fotoğrafsız çözme reddedildi; mesaj "fotoğraf zorunlu". |
| USR 06-b | Görevli 2, Görevli 1'in üstlendiğini çözemez | HTTP (yerel yedek) | 2026-12-19 | Yerel demo (`campus-demo`, 127.0.0.1:8081, seed `001_ornek.sql`), Python `requests` betiği; arayüz ve cihaz kullanılmadı | Geçti (yerel yedek, HTTP): başka görevlinin çözme isteği `403 FORBIDDEN`. Canlıda ve web arayüzünde denenmedi. |
| USR 06-c | Görevli 1 fotoğraf ve notla çözer, öğrenciye haber oluşur | Web ve Android | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS; Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: fotoğraf ve notla çözüldü, durum `Çözüldü` oldu, öğrenciye haber gitti. |
| USR 07-a | Öğrenci ve görevli hesabıyla iki rolün ekranı açılır | Android ve web | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS; Chrome (sürüm kaydedilmedi), canlı VPS | Geçti: öğrenci ekranı Android'de, görevli ekranı web'de açıldı. |
| USR 07-b | Yanlış parola hata verir | Android ve web | 2026-12-19 | Samsung A35 (Windows'ta görünen ad), Android 17, One UI 9.0, APK v0.9.0, canlı VPS | Geçti: yanlış parolada "geçersiz e-posta ya da şifre"; içeri alınmadı. Web'de yanlış parola ayrıca denenmedi. |
| USR 07-c | Öğrencinin görevli listesine erişimi reddedilir (`403`) | HTTP | 2026-12-19 | Chrome (sürüm kaydedilmedi), canlı VPS | Geçti (arayüz gözlemi): öğrenci hesabıyla web'de görevli ekranına erişilemedi. İlk denemede genel "e-posta ya da parola hatalı" mesajı alındı; HTTP `403` doğrudan sınanmadı. |

### Sınır kontrollerinin yöntemi

- **5 MB üstü fotoğraf (USR 01-e):** mobil istemci fotoğrafı küçültüp sıkıştırdığı için telefondan bu boyutta yükleme oluşturulduğu varsayılmaz. İstemci sınırı mevcut birim testiyle, sunucu sınırı ise 5 MB üstü sahte bir dosyanın doğrudan HTTP ile (`curl`) yüklenmesiyle sınanır. İsteğin yanıtı ve hangi katmanın reddettiği kaydedilir. Kalıcı test verisi oluşmaması için bu deneme önce yerel ağ yedeğinde yapılır; canlıda ayrıca denenirse satıra yazılır. Parola komut satırına yazılmaz.
- **Kampüs dışı konum (USR 01-f):** bina seçimi bu senaryoyu tetiklemez. Canlıda konum İskenderun dışında (ör. Antakya ya da Adana) olmalıdır; yerel yedekte `.env.example` dikdörtgeninin dışındaki herhangi bir nokta yeter. GPS gerçekten oraya taşınamazsa emülatörde sahte konum verilir. Beklenen sunucu yanıtı `422` ve uygulamada hata mesajıdır; gözlenmeden geçti yazılmaz.
- **Yetkisiz işlem (USR 07-c):** öğrenci hesabının belirteciyle görevli listesi isteği atılır; sonuç ve kanıt satıra yazılır.

## Açık noktalar

| Konu | Durum |
| --- | --- |
| Canlıda ikinci öğrenci ve ikinci görevli hesabı | Lider hesapların açıldığını yazdı, ama turda yalnızca bir öğrenci ve bir görevli hesabı elde vardı. İkinci öğrenci ve ikinci görevli gelmeden USR 02-c, 03-c, 05-b, 06-b canlıda ve arayüzden denenemez (yalnız yerel yedekte HTTP ile gözlendi). |
| Android cihazın sahibi, modeli ve Android sürümü | Doğrulanmadı; gerçek cihaz Yusuf'ta ([#238](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/238)). |
| VPS provası | Lider 18–19 Aralık için planladı ([#181](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/181) yorumu); tarih ve cihaz o turda tabloya yazılır. |
| Kampüs sınırı | Canlıda İskenderun geneli (lider, 16 Aralık); yerelde `.env.example` örneği. Yukarıdaki "Bilinen risk" bölümü. |
| Yerel yedekte telefonda düz HTTP | Doğrulanmadı; büyük olasılıkla çalışmaz. VPS provasında denenir, çalışmazsa emülatör ya da yalnız web (yukarıdaki "Cihazlar ve roller"). |
| Demo süresi | Teslim planında süre çelişkili (25 dakika ya da 2 × 10 dakika); hocaya soruldu mu, cevap geldi mi **doğrulanmadı**. Bu senaryo 10 dakikalıktır. |
| Elle kabul tablosu | Kısmi tur 19 Aralık'ta yapıldı: 26 satırdan 25 geçti (20'si canlıda cihaz ve web ile, 5'i yerel yedekte HTTP ile: 01-e, 02-c, 03-c, 05-b, 06-b), 1 kapsam dışı. Bu beş satır canlıda ikinci hesaplarla ve arayüzden hâlâ denenmedi; hesaplar gelirse tekrarlanır. Kalan satırlar hesaplar gelince ve yerel yedekte yapılacak. |
