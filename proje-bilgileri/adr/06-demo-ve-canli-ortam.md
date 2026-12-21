---
title: "ADR-06: Demo ve Canlı Ortam"
durum: Kabul edildi
son-guncelleme: 2026-12-21
---

# ADR-06: Demo ve Canlı Ortam

← [ADR şablonu](00-adr-template.md) · [ADR-04](04-cok-dilli-web-ve-servisler.md) · [İndeks](../00-index.md)

## Durum

**Kabul edildi (21 Aralık 2026, lider kararı, #389).** Metin yapay zekanın yazdığı taslaktı; karar uygulamada olduğu için kabul edildi. Demo verisi canlıya yüklenmedi; HTTPS ile canlı ortam 11 Aralık 2026'da VPS'te açıldı ([#167](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/167)).

## Bağlam

- Proje bir ders projesidir, canlı demo ve sunum içindir; üretim sistemi değildir (tek kampüs, en fazla birkaç yüz kullanıcı).
- Sunucu ve veritabanı `compose.prod.yaml` ile konteynerde çalışır. [Teslim planı](../planlar/2026-11-24-teslim-plani.md) "bitti" tanımında bunu şöyle koyar: HTTPS "olursa" kapsamında; VPS yoksa demo yerel ağda yapılır ve README'de adım adım yazılır. VPS 11 Aralık 2026'da kuruldu; adres `https://194-62-52-90.sslip.io` ([#167](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/167)). Bu adres bir `sslip.io` alt alan adı: kendi satın alınmış bir alan adı değil.
- Sunucu yalnızca HTTP ile `8080`'den açılıyordu; giriş bilgileri ve belirteçler şifresiz gidiyordu.
- Demo verisi (`db/seed/001_ornek.sql`, `002_demo.sql`) tüm sahte hesaplar için aynı parolayı (`Demo.1234`) kullanır ve bu parola **herkese açık repoda yazılıdır**. Bu veri canlı sunucuya yüklenirse repoyu okuyan herkes görevli olarak girebilir.
- Canlıda kayıt ekranı yok; hesapları bir yolla açmak gerekir.
- Ekip kararı (lider, 24 Kasım 2026, [PR #202](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/202) incelemesi): demo verisi canlıya yüklenmez.

## Seçenekler

| Seçenek | Artı | Eksi |
| --- | --- | --- |
| **A. Yalnızca HTTP, `8080` açık** | Sıfır ek bileşen | Giriş bilgileri ve belirteçler şifresiz gider; hoca güvenliği soracak |
| **B. Caddy ile HTTPS (`https` profili)** | Sertifikayı kendisi alıp yeniler, yapılandırma birkaç satır (`Caddyfile`), 6 MB üstü isteği sunucuya ulaştırmaz | Alan adı ve açık 80/443 portları gerekir; canlıda doğrulandı: `sslip.io` adıyla Let's Encrypt sertifikası alındı, `GET /health` 200 |
| **C. Nginx + certbot** | Yaygın | Sertifika yenilemesi ayrı bir iş; yapılandırma B'den uzun. 9 Kasım'da elendi |
| **D. Demo verisini canlıya da yükle, parolayı değiştir** | Demo canlıda da aynı veriyle açılır | Parolayı değiştirmek unutulursa hesaplar açık kalır; seed dosyasındaki parola yine repoda. Reddedildi |
| **E. Canlıda hesapları ayrı betikle aç** | Her hesap kendi parolasıyla, parola repoda yok | Hesap açma elle yapılır |

## Karar

1. **İki dağıtım yolu.**
   - **VPS ve alan adı varsa:** Caddy ile HTTPS (B). `compose.prod.yaml` içinde isteğe bağlı `https` profili; ayarlar `Caddyfile`'da.
   - **VPS yoksa:** demo yerel ağda yapılır, HTTPS olmadan; adımlar README'de. Sunucu portu yalnızca `SUNUCU_ADRESI=0.0.0.0` yazılınca yerel ağa açılır ve trafik şifresiz gider; bunun bilerek yapılan bir ödünleşim olduğu README'de yazılır.
2. **Demo verisi canlıya yüklenmez.** `001_ornek.sql` ve `002_demo.sql` yalnızca kendi bilgisayarında ve yerel ağ demosunda kullanılır. Canlıda hesaplar `db/hesap/hesap-ekle.sql` ile (E) açılır: parola komut satırına yazılmaz, `PAROLA` ortam değişkeninden okunur (en az 10 karakter), betik hata verirse parola ve parola özeti ne ekrana ne de veritabanı günlüğüne düşmez.
3. **Varsayılan kapalı.** Sunucunun `8080` portu varsayılan olarak yalnızca `127.0.0.1`'e açılır; HTTPS profilinde dışarıdan gelen her istek Caddy'den geçer. Caddy'nin arkasında istek sınırının kullanıcı başına sayılması için Caddy ağda sabit adres alır ve sunucu `X-Forwarded-For` başlığına yalnızca o adresten (`TRUSTED_PROXIES`) gelen istekte güvenir.
4. **Canlıya yanlışlıkla yüklenirse:** demo hesapları hemen silinir ya da parolaları değiştirilir (README'de yazılı).

## Sonuçlar

### Avantajlar

- Repoda açık yazılı bir parolayla canlı sunucuya girilemez.
- HTTPS yolunda sertifika yönetimi Caddy'de; ek bir yenileme işi yok.
- Varsayılanlar güvenli: yanlışlıkla `8080` dışarıya açık kalmaz, hesap parolası komut satırında görünmez.
- Demo, internet olmadan yerel ağda da yapılabilir.

### Değiş tokuşlar

- Canlı demoda önceden hazır 10 bildirimlik veri yok; canlıda veri elle ya da uygulamadan oluşturulur. Hazır veriyle demo yalnızca yerel ağda.
- Yerel ağ demosu şifresizdir (HTTPS yok); gerçek kişi verisi bu ortamda kullanılmamalı.
- Hesap açma elle ve süper kullanıcıyla yapılır (`CREATE EXTENSION` ve günlük ayarı için gerekli); en az yetki ilkesine tam uymaz, bilinçli bir ödünleşimdir.
- Docker bulunmayan bir bilgisayarda bu düzenin hiçbiri yerelde sınanamaz (bu taslağı yazan ortamda Docker çalışmıyordu).

### Uygulama durumu (2 Aralık 2026)

| Madde | Durum |
| --- | --- |
| Demo verisinin canlıya yüklenmemesi (README) | [PR #202](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/202), birleşti |
| Caddy ile HTTPS, hesap açma betiği, `TRUSTED_PROXIES`, `8080` varsayılanı | [PR #203](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/pull/203), birleşti |
| Sertifika alma, imajın derlenmesi, Caddy'nin canlı çalışması | **Doğrulandı** (11 Aralık, [#167](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/167) yorumları) |

## Açık sorular

- ~~Bir VPS ve alan adı var mı?~~ VPS var ve çalışıyor; sağlayıcı kayıtlarda yok (doğrulanmadı). Alan adı `sslip.io` alt alan adı.
- Demo hangi ortamda ve ne zaman yapılacak (sunum tarihi hocaya soruluyor)?
- Canlıda hazır veri istenirse, parolası herkese açık olmayan ayrı bir demo seed'i mi yazılmalı?

## Değişiklik geçmişi

| Tarih | Değişiklik |
| --- | --- |
| 2026-12-02 | İlk taslak (#229). Kaynak: lider incelemesi (24 Kasım), PR #202 ve #203, #167 |
| 2026-12-21 | Durum "Önerildi"den "Kabul edildi"ye çevrildi (lider kararı, #389) |
