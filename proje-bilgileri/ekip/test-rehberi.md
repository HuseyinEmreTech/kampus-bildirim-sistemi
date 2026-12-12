---
title: E2E Test ve Demo Rehberi
durum: Güncel
son-guncelleme: 2026-12-12
---

# E2E Test ve Demo Rehberi

← [İndeks](../00-index.md)

Gerçek sunucuya HTTP isteği atan E2E testleri ve yerel demo kurulumu. Testler yalnızca sahte veri içeren, bu iş için ayrılmış veritabanında çalıştırılır. Diğer test takımları (Dart, Flutter, Python servis, C#, web) ve CI işleri: [geliştirme süreci](../08-development-process.md#test).

## 1. Gereksinimler

- Python 3.12, Git ve Git Bash.
- Yerel PostgreSQL ve sunucu için Docker Desktop veya Podman.
- Dört sahte seed hesabı; gerçek hesap veya gerçek öğrenci fotoğrafı kullanılmaz.

## 2. Kurulum

Proje kökünde, Git Bash'te:

```bash
python -m venv .venv
source .venv/Scripts/activate
python -m pip install pytest==9.2.0 requests==2.34.2
```

Linux'ta etkinleştirme yolu `.venv/bin/activate` olur. `pytest` yerine `python -m pytest` kullanılır. Aynı sürümler `test/e2e/requirements.txt` içindedir; CI bu dosyayla kurar (`python -m pip install -r test/e2e/requirements.txt`).

## 3. Sunucu ve demo verisi

Demo **yerel bilgisayarda veya yerel ağda** yapılır. Aşağıdaki komutlar VPS'te ya da gerçek kullanıcıların veritabanında çalıştırılmaz. `campus-demo` proje adı, mevcut canlı compose projesinden ayrı konteyner ve disk oluşturur.

Git Bash'te, temiz demo kurulumu için:

```bash
cp .env.example .env
# .env içinde POSTGRES_DB=campus ve POSTGRES_USER=campus kullan.
# POSTGRES_PASSWORD, APP_DB_PASSWORD ve iki farklı JWT sırrını (en az 32 karakter) doldur.
SUNUCU_ADRESI=127.0.0.1 docker compose -p campus-demo -f compose.prod.yaml up -d --build
docker compose -p campus-demo -f compose.prod.yaml exec -T db \
  psql -U campus -d campus -v ON_ERROR_STOP=1 < db/seed/001_ornek.sql
```

`compose.prod.yaml` burada yalnızca sunucuyla veritabanını birlikte kurmak için, **ayrı yerel proje adıyla** kullanılır. Açık demo parolaları canlıya yüklenmez. Seed komutu temiz demo veritabanına bir kez uygulanır; hata oluşursa devam edilmez. `.env` commit'e girmez.

`http://127.0.0.1:8080/health` yanıtı `OK` olmalı. Android telefondan yerel ağ provasında sunucunun LAN adresi kullanılır ve compose başlatırken `SUNUCU_ADRESI=0.0.0.0` seçilir; bu kurulum internetten erişilebilir yapılmaz.

Sahte hesaplar: `ayse@ornek.edu`, `mehmet@ornek.edu` (Student), `zeynep@ornek.edu`, `ali@ornek.edu` (Staff). Ortak parola yalnızca demo içindir: `Demo.1234`.

> **Yalnızca kendi bilgisayarında.** Bu adımlar yerel deneme içindir. Canlı sunucuya (VPS) seed **yüklenmez**: demo parolası bu repoda açık yazıyor, yani canlıda herkes `zeynep@ornek.edu` ile görevli olarak girebilir. Canlıda hesaplar hesap açma betiğiyle, her biri ayrı parolayla açılır (#203). Canlıya yanlışlıkla yüklendiyse demo hesapları hemen silinir ya da parolaları değiştirilir.

## 4. Testleri çalıştırma

```bash
E2E_BASE_URL=http://127.0.0.1:8080 python -m pytest test/e2e -v
```

Testler yeni bildirimler ekler. Sunucu dakikada varsayılan beş giriş kabul eder. Oturumlar test süresince hesap başına saklanır; yerelde art arda koşular arasında bir dakika bekle veya yalnızca test sunucusunu yeniden başlat. Yalnızca `dart run` ile doğrudan açılan test sunucusuna `LOGIN_RATE_LIMIT_PER_MINUTE=100` verilebilir ([#210](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/210)); `compose.prod.yaml` bu değişkeni sunucuya aktarmaz, canlı varsayılanı 5 kalır.

## 5. Beklenen sonuç

`test/e2e/test_bildirim_akisi.py` içinde dokuz test çalışır. Sunucu kapalıysa yerel koşu gerekçesiyle atlanır. Kabul doğrulamasında dokuz test de `PASSED` olmalı, atlanan veya beklenen başarısız test bulunmamalı.

- Yanlış parola ve girişsiz istek reddedilir; öğrenci görevli listesini göremez.
- Öğrenci bildirim açar, tek görevli üstlenir; başka görevli çözemez. Üstlenen görevli sonuç fotoğrafıyla çözer ve öğrenciye bildirim gider.
- Detay ucu önce sahibine `200`, sonra diğer öğrenciye JSON `404 NOT_FOUND` döner. Önce sahibin `200` alması şarttır; eksik route'un `404` üretmesi kabul kanıtı değildir ([#159](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/159)).
- Öğrenci kendi bildiriminin fotoğrafını detaydaki `photoUrl` ile `GET /files/...` üzerinden alır: `200`, `image/png` ([#304](https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi/issues/304)).
- İkinci çözme `409` döner; sonuç fotoğrafı olmayan çözüm ve 5 MB üstü bildirim fotoğrafı reddedilir. Hatalarda `code` ve `details` sınanır.

## 6. GitHub Actions

`.github/workflows/ci.yml` içindeki `E2E (PostgreSQL 16)` işi geçici PostgreSQL'e migration'ları sırayla uygular, sahte seed'i yükler, gerçek veritabanı testlerini çalıştırır, Dockerfile'dan sunucuyu kurar ve `/health` hazır olunca HTTP testlerini çalıştırır.

`E2E_ZORUNLU=1` ile kapalı sunucu atlanmak yerine hata verir. CI önce kapalı portta çıkış kodu `1` ve adresli hata mesajını birlikte doğrular. E2E işi test sunucusuna `LOGIN_RATE_LIMIT_PER_MINUTE=100` aktarır. İş her PR'da ve `main`'e push'ta çalışır, ama `main` korumasında zorunlu kontrol değildir; güncel kanıt PR'ın Actions kaydıdır. Aynı dosyadaki `PostgreSQL ve HTTP güvenlik` işi ayrıca sunucuyu `dart run` ile açıp `test/security/check_http.py` ile güvenlik başlıklarını, CORS'u ve çıkışı sınar.

## 7. Sık hatalar

| Belirti | Kontrol |
| --- | --- |
| `pytest` tanınmıyor | `python -m pytest` kullan. |
| `collected 0 items` | Dosya `test_` ile başlamalı ve `test/e2e` içinde olmalı. |
| Sunucu kapalı, testler atlandı | Yerel koşuda beklenir; kabul/CI için `E2E_ZORUNLU=1` gerekir. |
| Detay testinde sahibin isteği `404` | Detay ucunun bulunduğu sürümün çalıştığını kontrol et; testi gevşetme. |
| `429` | Beş giriş sınırını ve temiz test sunucusunu kontrol et. |
| PowerShell'de `<` hatası | Yukarıdaki seed komutunu Git Bash'te çalıştır. |
