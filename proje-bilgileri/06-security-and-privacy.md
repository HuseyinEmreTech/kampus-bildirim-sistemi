---
title: Güvenlik ve Gizlilik
durum: Taslak
son-guncelleme: 2026-12-12
---

# Güvenlik ve Gizlilik

← [İndeks](00-index.md)

## Kapsam

Uygulama kampüs sorunlarını (arıza, temizlik, güvenlik) bildirmek içindir; kişileri bildirme aracı değildir. Kategoriler bunu yansıtır: `Ariza`, `Temizlik`, `Guvenlik`, `Diger`.

## Riskler ve kararlar

| Risk | Karar |
| --- | --- |
| Fotoğrafta kişi görünebilir | Bildirim ekranında "fotoğrafta kişi olmamasına dikkat edin" uyarısı |
| Fotoğraf dosyasında konum (EXIF) olabilir | Yüklemede EXIF temizlenir; konum yalnızca formdan alınır |
| Konum kişisel veridir | Yalnızca bildirim anında ve kampüs içindeyse alınır; sürekli takip yok |
| Yetkisiz erişim | Rol tabanlı yetki; öğrenci yalnızca kendi bildirimlerini, görevli tüm bildirimleri görür; her endpoint'te sunucu tarafında kontrol |
| Fotoğraf adresini bilen herkes görebilir | Fotoğraf `GET /files/{reportId}/{ad}` ile giriş yapmış ve yetkili kullanıcıya sunulur: öğrenci yalnızca kendi bildiriminin, görevli her bildirimin fotoğrafını görür (Rule 01). Yetkisiz, olmayan ve bildirime ait olmayan adres aynı `404`'ü alır; dosyanın varlığı sızmaz. Adres sunucunun saklanan adresiyle birebir eşleşmeli, yol aşma (`..`) eşleşemez |
| Sahte veya spam bildirim | İstek hız sınırı (rate limit); açıklama ve fotoğraf zorunlu |
| Zararlı dosya yükleme | Yalnızca jpeg ve png, en fazla 5 MB; dosya adını sunucu üretir; çalıştırılabilir dosya kabul edilmez |
| Gizli bilgi sızması | `.env` ve `.env.*` ignore, `.env.example` takip edilir; şifre ve anahtar koda girmez |
| Parola saklama | Düz metin değil; güvenli hash (bcrypt veya argon2) |
| Aktarım | Canlıda HTTPS |
| SQL Injection | Yalnızca parametreli sorgu |
| Yapay zeka üretimi kod | Çıktı okunur, statik analizle taranır; anlaşılmayan kod projeye alınmaz |
| Saklama süresi | Çözülen bildirimlerin fotoğrafı belirli süre sonra silinir (süre belirlenecek) |

## Uygulanan güvenlik sınırları (#232)

- Erişim ve yenileme JWT'lerinde sayısal `exp` zorunludur; imza, yayıncı ve süre denetimine ek olarak eksik bitiş zamanı reddedilir.
- HTTP yanıtları `X-Powered-By` içermez. Dart HTTP sunucusunun eski filtreyi yeniden eklememesi için `X-XSS-Protection: 0` açıkça yazılır; OPTIONS yanıtları da güvenlik başlıklarından geçer.
- Fotoğrafın dosya imzası JPEG veya PNG olmalı ve bildirilen tür tam olarak `image/jpeg` veya `image/png` ile eşleşmelidir. `image/jpg`, `application/octet-stream`, farklı büyük/küçük harf ve imza/tür uyuşmazlığı reddedilir. İstemcinin beyanı tek başına yeterli değildir. EXIF yeniden kodlamayla temizlenir.
- Dosya sınırı 5 × 1024 × 1024 bayt, piksel sınırı 25 milyon pikseldir. Bayt sınırında 5 MB mesajı; piksel sınırında ayrı bir piksel mesajı döner (`400 VALIDATION_ERROR`). Bozuk resim geçersiz biçim olarak reddedilir.
- `POST /api/auth/logout` gövdesindeki `refreshToken` SHA-256 özetiyle ilgili oturum iptal edilir. Belirteç düz metin saklanmaz. Çıkış tekrarlandığında veya bilinmeyen belirteç gönderildiğinde `204`; eksik/geçersiz gövdede `400` döner. İptal edilen belirteç yenilemede `401` alır. Mevcut yeniden kullanım koruması gereği iptal edilmiş belirteçle yenileme denemesi kullanıcının diğer açık yenileme oturumlarını da kapatır.
- Çıkış erişim JWT'sini anında iptal etmez; mevcut erişim belirteci kalan ömrü boyunca (en fazla 15 dakika) geçerlidir. Mobil ve web istemcileri önce yerel oturumu silip çıkış ucunu çağırır. Ağ erişimi yoksa yerel çıkış tamamlanır; uzaktan iptal doğrulanmış sayılmaz.
- `CORS_ORIGINS` virgülle ayrılan tam kaynak adresleridir; örnek: `http://localhost:8000,https://demo.example`. Yol, sonda `/`, sorgu, kullanıcı bilgisi ve `*` kabul edilmez; hatalı ayar sunucuyu başlatmaz. Boş/eksik ayarda hiçbir kaynak `Access-Control-Allow-Origin` almaz. İzinli kaynağa kendi adresi yazılır ve `Vary: Origin` eklenir. CORS kimlik doğrulama yerine geçmez; tarayıcı dışı istemciyi engellemez. Üretim compose dosyası bu ayarı sunucuya aktarır.
- Python rapor servisi HTTP hatalarında `{error: {code, message, details}}` biçimini kullanır. Geçersiz filtre `400 VALIDATION_ERROR` döner; doğrulama ayrıntısında yalnızca alan yolları bulunur. Ham istek, belirteç ve iç istisna ayrıntısı kullanıcıya döndürülmez.

Uç sözleşmesi: [API tasarımı](05-api-design.md). Kaynak yapılandırması: [ortam örneği](../.env.example).

## Kişisel veri

Fotoğraf, konum, ad ve e-posta kişisel veri olabilir. Hangi verinin neden toplandığı, ne kadar saklandığı ve kimin gördüğü README'de yazılır. Bu bir ders projesidir; hukuki görüş yerine geçmez.

## Demo verisi

Sunumda ve testte yalnızca sahte kullanıcı ve sahte fotoğraf kullanılır; gerçek öğrenci verisi konmaz. Örnek veri `data/` altında sahte değerlerle tutulur.

## Doğrulanacak testler

- Yanlış rol, başkasının bildirimi, geçersiz dosya türü ve boyutu
- Rate limit
- EXIF temizleme

## Giriş denemesi sınırı

Giriş sınırının süreç testleri `PORT=0` ile kendi sunucusunu açar; işletim sisteminin seçtiği port başlangıç günlüğünden okunur. Böylece 8080 başka bir süreçte açıkken de istekler testin kendi sunucusuna gider. `PORT` tanımsızsa 8080 kullanılır; 0-65535 dışındaki veya tam sayı olmayan değer sunucuyu çıkış kodu 1 ile durdurur. Bu ayar doğrudan `dart run` içindir; canlı compose'un port eşlemesi değişmez.

PORT sınırları saf yapılandırma fonksiyonunda sınanır; geçersiz ayarla gerçek sunucunun dinlemeye başlamadan çıkması da ayrı bir süreç testiyle doğrulanır. Hazır olma okuyucusu JSON olmayan ve hazır olmayı bildirmeyen günlük satırlarını atlar. Süreç testleri soğuk derleme için en fazla 45 saniye hazır olma süresi ve test başına 2 dakika üst sınır kullanır; sunucu erken kapanırsa beklemek yerine test hemen başarısız olur.

Sunucu `LOGIN_RATE_LIMIT_PER_MINUTE` değerini başlangıçta okur. Tanımsızsa IP başına dakikada 5 giriş isteği kabul edilir. Başarılı ve başarısız girişler sayılır. Sıfır, negatif, boş veya tam sayı olmayan değerde sunucu açılmaz. Daha yüksek değer yalnızca `dart run` ile doğrudan çalıştırılan test sunucusunda verilebilir; demo için kullanılan `compose.prod.yaml` bu değişkeni sunucuya aktarmıyor. Canlı compose varsayılanı 5 olarak kalır.
