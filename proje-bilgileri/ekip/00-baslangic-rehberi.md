---
title: Başlangıç Rehberi
durum: Güncel
son-guncelleme: 2026-12-22
---

# Başlangıç Rehberi

← [İndeks](../00-index.md) · [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md)

Ekibe yeni katıldıysan buradan başla. Sırayla oku ve uygula; her adımın sonunda ne görmen gerektiği yazıyor.

## 1. Önce bunları oku (30 dakika)

1. [Proje kapsamı](../01-project-scope.md): ne yapıyoruz, neden.
2. [Kullanıcı hikayeleri](../04-user-stories.md): uygulama kime ne yapıyor.
3. [Domain tasarımı](../03-domain-design.md): bildirimin durumları ve kurallar (Rule 00-07).
4. [Kod mimarisi ve korumalar](../11-kod-mimarisi-ve-korumalar.md): kod nereye yazılır, nereye yazılmaz.
5. [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md): kim ne yapıyor, nasıl çalışıyoruz.
6. [Görev adımları](gorev-adimlari.md): her görev issue'dan birleşmeye kadar bu adımlarla, harfiyen yürür.
7. Kendi plan dosyan: [Hüseyin Emre](huseyinemretech.md), [Ertuğrul Pekdemir](ertrlpkdmr.md), [Çağdaş Kemal Ağca](cagdas3307.md), [Yusuf Ekenel](yusufekenel.md), [Fatma Müberra Yener](muberrayener.md), [Emir Kerem Çakıcı](emirkerem.md), [Murat Yaman](yamanmurat.md).

## 2. Kurulum

Sürümler projede kullanılanla aynı olmalı; daha eskiyse güncelle.

| Araç | En az | Nereden | Kontrol komutu |
| --- | --- | --- | --- |
| Git | 2.40 | [git-scm.com](https://git-scm.com/downloads) | `git --version` |
| Flutter (Dart'ı içerir) | 3.47.0 (Dart 3.13.0) | [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install) | `flutter --version` |
| Android Studio (Android SDK ve emülatör) | güncel | [developer.android.com/studio](https://developer.android.com/studio) | `flutter doctor` |
| VS Code ve Flutter eklentisi | güncel | [code.visualstudio.com](https://code.visualstudio.com) | |
| Docker Desktop **veya** Podman (PostgreSQL ve `compose.yaml` servisleri için) | güncel | [docker.com](https://www.docker.com/products/docker-desktop/) / [podman.io](https://podman.io) | `docker --version` veya `podman --version` |
| GitHub CLI (isteğe bağlı; `gorev-kontrol.sh pr` için gerekli) | güncel | [cli.github.com](https://cli.github.com) | `gh --version` |
| Python (yalnızca `services/python-report-service` ve `test/e2e` için) | 3.12 (CI'daki sürüm) | [python.org](https://www.python.org/downloads/) | `python --version` |
| .NET SDK (yalnızca `services/rapor-istatistik` için) | 10 (CI'da `10.0.x`) | [dotnet.microsoft.com](https://dotnet.microsoft.com/download) | `dotnet --version` |

Bitince çalıştır:

```bash
flutter doctor
```

Beklenen: Flutter, Android toolchain ve Android Studio satırları `[✓]`. `[!]` olan satır varsa çıktıyı kurulum issue'na yapıştır.

Git'e kendini tanıt (GitHub'daki e-postanla aynı olsun, yoksa commit'lerin profiline bağlanmaz):

```bash
git config --global user.name "Ad Soyad"
git config --global user.email "github-e-postan@ornek.com"
```

## 3. Repo'yu al

GitHub'dan gelen daveti kabul et (e-posta veya github.com/notifications). Sonra:

```bash
git clone https://github.com/HuseyinEmreTech/kampus-bildirim-sistemi.git
cd kampus-bildirim-sistemi
```

Bağımlılıkları kur ve mimari testi çalıştır (kök `pubspec.yaml` bir Dart workspace'i, bütün paketleri birlikte kurar):

```bash
flutter pub get
dart test test/architecture_test.dart
```

Beklenen: `All tests passed!`

Git kancalarını bir kez kur ([görev adımları](gorev-adimlari.md) 0. bölüm):

```bash
bash scripts/hook-kur.sh
git config --get core.hooksPath
```

Beklenen: `.githooks`. Bundan sonra her commit'te `pre-commit` ve `commit-msg`, her push'ta `pre-push` kancası `scripts/gorev-kontrol.sh`'ı çalıştırır.

Veritabanı, sunucu, web istemcisi ve servisleri çalıştırmak için: [README §10](../../README.md#10-kurulum-ve-çalıştırma).

## 4. Bir görevin baştan sona yolu

Örnek: sana 12 numaralı issue atandı.

```bash
# 1. main'i güncelle
git switch main
git pull --ff-only

# 2. Görev için branch aç (issue numarası + kısa ad)
git switch -c feature/12-giris-ekrani

# 3. Önce testi yaz, kırmızı olduğunu gör, commit at (mesaj Türkçe ve önekli)
git add packages/app/test/...
git commit -m "test: giriş ekranı e-posta doğrulaması (#12)"

# 4. En küçük kodu yaz, testi yeşile çevir, commit at
git add packages/app/lib/mobil/features/auth/presentation/login_screen.dart
git commit -m "feat: giriş ekranında e-posta doğrulaması (#12)"

# 5. Göndermeden önce kontrol et
dart format .
dart analyze --fatal-infos
(cd packages/<paket> && dart test)   # packages/app için: (cd packages/app && flutter analyze --fatal-infos && flutter test)
bash scripts/gorev-kontrol.sh      # dal kontrolü; kanca push'ta da çalıştırır

# 6. Gönder
git push -u origin feature/12-giris-ekrani
```

Sonra GitHub'da **Compare & pull request**: başlık `feat: <Türkçe kısa özet> (#12)` (repo squash-only, başlık `main`'deki commit mesajı olur), şablonun her alanını ve "Adım kanıtı" bölümünü doldur, açıklamaya `Closes #12` yaz, inceleyici olarak Hüseyin Emre'yi ekle. PR açılınca `bash scripts/gorev-kontrol.sh pr <PR-no>` çalıştır. Komutların ve adımların tam listesi: [görev adımları](gorev-adimlari.md).

İnceleme yorum gelirse aynı branch'te düzelt, commit at, `git push`. PR birleşince branch otomatik silinir; sen de yerelde `git switch main && git pull` yap.

**Asla:** `main` üzerinde çalışma, `git push --force` kullanma, başkasının branch'ine sormadan commit atma, kancayı `--no-verify` ile atlama. `main` korumalı: doğrudan push ve force push reddedilir, birleşme için kod sahibi onayı gerekir.

Commit önekleri: `feat:` (özellik), `fix:` (hata), `test:` (test), `docs:` (doküman), `refactor:` (davranışı değiştirmeyen düzenleme), `chore:` (ayar, bağımlılık).

## 5. Yapay zeka ile nasıl çalışıyoruz

Bu ders yapay zeka destekli geliştirme dersi; yapay zeka kullanmak beklenen bir şey. Ama hoca kodları soracak: **anlatamadığın satır senin değildir.**

Adımlar:

1. **Bağlam ver.** Aracına önce [AGENTS.md](../../AGENTS.md) dosyasını okut (Claude Code bunu `CLAUDE.md` üzerinden kendisi okur), sonra issue metnini yapıştır.
2. **Küçük iste.** "Tüm ekranı yaz" değil, "giriş ekranına e-posta alanı ekle, doğrulamasıyla" gibi.
3. **Önce plan iste, sonra kod.** "Kod yazmadan önce ne yapacağını ve hangi dosyalara dokunacağını söyle." Dokunulmayacak dosyalar listesindeki bir dosya geçiyorsa durdur.
4. **Özeti ve varsayımları oku.** Anlamadığın her satırı sor: "Bu satır ne yapıyor, neden gerekli?"
5. **Testleri sen çalıştır.** Araç "testler geçiyor" dese de kendin çalıştır.
6. **Commit'ten önce denetlet.** `bash scripts/gorev-kontrol.sh staged`. Claude Code'da repodaki `gorev-kontrol` skill'i (`.claude/skills/gorev-kontrol/`) aynı işi yapar; Codex, Copilot, OpenCode ve Gemini için aynı komutlar AGENTS.md 8. maddede.
7. **PR şablonundaki yapay zeka bölümünü doldur:** araç ve model adı (örn. "Claude Opus 5.5"; yalnızca "Claude" yetmez), neden o araç, kullanılan skill, ne sordun, çıktıda neyi değiştirdin, token, neyi anlamadın, geliştirme ortamı, çalıştırılan araçlar ve sürümleri. `gorev-kontrol.sh pr` altı alana bakar: "Araç ve model", "Kullanılan skill", "Çıktıda neyi değiştirdim", "Geliştirme ortamı", "Çalıştırılan araçlar", "Anlamadığım". Bunlardan biri yoksa ya da boşsa hata verir; "Kullanılan skill" dışındakilerde "yok" ya da "-" da hatadır (skill kullanmadıysan "yok" yazabilirsin). Betik "(… dolduracak)" gibi yer tutucuları dolu sayar, ama incelemede kabul edilmez; gerçek bilgiyi yaz. Ayrıntı: [Yapay zeka kullanımı](../09-ai-usage.md).

Yasaklar:

- Testi geçsin diye testi değiştirmek ya da silmek.
- Yeni paket eklemek (gerekiyorsa issue'da sor; paketin güncel ve güvenilir olduğu kontrol edilir).
- Gizli bilgi, şifre, gerçek öğrenci verisi ve başkasının kişisel bilgisini prompt'a yapıştırmak.
- Araç "bunu da düzelttim" diyerek görev dışı dosyalara dokunduysa o değişikliği almak.

## 6. Takıldığında

- 30 dakikadan fazla takıldıysan issue'ya yorum yaz: ne yapmaya çalıştın, ne denedin, hata mesajı (tam metin).
- Hata mesajını yapay zekaya da, ekibe de **olduğu gibi** yapıştır; özetleme.
- Kurulum sorunları için `flutter doctor -v` çıktısını ekle.

## 7. Her çalıştığın gün: günlük rapor

[Şablonu](../Templates/gunluk-rapor.md) kopyala, `proje-bilgileri/ekip/raporlar/<kullanıcı-adın>/YYYY-MM-DD.md` olarak kaydet (klasör varsa kendi klasörünü kullan; ör. `huseyin-emre/`, `yamanmurat/`; ad kuralı [görev adımlarıyla](gorev-adimlari.md) uyumlu) ve doldur: ne yaptın (issue ve PR numarasıyla), ne yapamadın ve neden, plandan ne değişti, hangi tercihi neden yaptın, yapay zekayı nasıl kullandın, nerede takıldın, sıradaki iş. 5-10 dakika sürer.

- Rapor o günün iş branch'inde commit'lenir, işin PR'ıyla birlikte girer. PR açmadığın günün raporu bir sonraki PR'a eklenir.
- Plan dosyandaki `## Raporlar` listesine bir satır ekle.
- Yalnızca kendi klasörüne yaz. Hoca kimin ne yaptığını sorduğunda bu raporlar ve PR'lar cevaptır; dönem sonundaki katkı raporun da buradan derlenir.
