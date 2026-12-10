---
title: Güvenlik ve Gizlilik
durum: Taslak
son-guncelleme: 2026-12-10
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

Sunucu `LOGIN_RATE_LIMIT_PER_MINUTE` değerini başlangıçta okur. Tanımsızsa IP başına dakikada 5 giriş isteği kabul edilir. Başarılı ve başarısız girişler sayılır. Sıfır, negatif, boş veya tam sayı olmayan değerde sunucu açılmaz. Daha yüksek değer yalnızca `dart run` ile doğrudan çalıştırılan test sunucusunda verilebilir; demo için kullanılan `compose.prod.yaml` bu değişkeni sunucuya aktarmıyor. Canlı compose varsayılanı 5 olarak kalır.
