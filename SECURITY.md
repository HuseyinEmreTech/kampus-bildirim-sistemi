# Güvenlik Politikası

**Campus Report** — kampüs sorun bildirim sistemi (Flutter mobil istemci, HTML/JS web istemcisi, Dart/Shelf sunucu, PostgreSQL 16; isteğe bağlı Python rapor ve C# istatistik servisleri). Bu depo, Yapay Zeka Destekli Yazılım Geliştirme dersi kapsamında geliştirilen bir **öğrenci projesidir**; ticari veya üretim sistemi değildir. Yine de güvenlik bildirimlerini ciddiye alıyoruz.

## Desteklenen sürümler

| Sürüm | Destek |
| --- | --- |
| `main` dalı (güncel geliştirme) | Evet |
| Eski sürümler / etiketli sürümler | Hayır |

## Güvenlik açığı bildirimi

Lütfen güvenlik açıklarını **herkese açık issue açarak bildirmeyin.** İki yol vardır:

1. **Özel güvenlik bildirimi (tercih edilen).** Bu depoda **Security → Report a vulnerability**. Bildirim gizli kalır ve yalnızca proje ekibi görür.
2. **E-posta:** `huseyinemre.tech@gmail.com` — konu satırına `[GÜVENLİK]` yazın.

### Bildirimde neler bulunmalı

- Açığın türü ve etkilenen bölüm (API ucu, dosya, ekran)
- Adım adım yeniden üretme (mümkünse örnek istek/yanıt)
- Olası etki ve varsa önerilen düzeltme
- İsteğe bağlı: nasıl anılmak istediğiniz

### Süreç

- Bildirimi mümkün olan en kısa sürede (hedefimiz **3 iş günü**) yanıtlar ve değerlendiririz.
- Doğrulanan açıkları, düzeltme yayımlanmadan önce kamuya açıklamayız; sizinle koordinasyonu koruruz.
- Düzeltmeden sonra, isterseniz katkınızı anarız.

## Kapsam

**Kapsam içi:** API uçları, kimlik doğrulama ve yetkilendirme, dosya yükleme/indirme, veritabanı erişimi, mobil/web istemci.

**Kapsam dışı:** Üçüncü taraf hizmetler (SonarQube Cloud, GitHub), sosyal mühendislik, hizmet dışı bırakma (DoS) testleri, otomatik tarayıcı gürültüsü.

## Uyguladığımız güvenlik uygulamaları

- **Sır yönetimi:** Şifre, token ve `.env` repoya girmez (`.gitignore`: `.env`, `.env.*`; yalnızca `.env.example` takip edilir). CI'ın kullandığı sırlar `SONAR_TOKEN` (SonarQube Cloud taraması) ve `CANLI_SSH_KEY` (canlıya otomatik dağıtım); ikisi de GitHub Secrets'tadır, değerleri repoda yazılı değildir. Canlı sunucunun sırları sunucudaki `.env` dosyasındadır. Bir sır sızarsa ilgili anahtar iptal edilip yenisi üretilir.
- **Statik analiz ve kalite:** Her PR'da ve `main`'e push'ta SonarQube Cloud Dart, Python ve web kaynaklarını tarar; Quality Gate (`SonarCloud Code Analysis`) `main` için zorunlu kontroldür. CI'da ayrıca `dart analyze --fatal-infos` ve gerçek HTTP üzerinde güvenlik başlığı/CORS testi (`test/security/check_http.py`) çalışır.
- **Sır taraması:** GitHub secret scanning ve push protection açıktır.
- **Bağımlılıklar:** GitHub Dependabot uyarıları ve güvenlik güncellemeleri açıktır (`.github/dependabot.yml` yok; düzenli sürüm güncellemesi PR'ı açılmaz).
- **Dal koruması:** `main`'e doğrudan push yoktur; Pull Request en az bir onay ve değişen yolun kod sahibinin onayıyla, yalnızca squash ile birleşir. Yeni commit gelince onay düşer. Koruma yöneticiye uygulanmaz; lider onaysız birleştirmeyi yalnızca iki durumda ve gerekçesini yazarak kullanır ([geliştirme süreci](proje-bilgileri/08-development-process.md)).

Ayrıntılı güvenlik ve gizlilik notları: [proje-bilgileri/06-security-and-privacy.md](proje-bilgileri/06-security-and-privacy.md). Mimari korumalar: [proje-bilgileri/11-kod-mimarisi-ve-korumalar.md](proje-bilgileri/11-kod-mimarisi-ve-korumalar.md).

## İletişim

Proje ekibi, roller ve GitHub hesapları: [README — Ekip ve çalışma düzeni](README.md).
