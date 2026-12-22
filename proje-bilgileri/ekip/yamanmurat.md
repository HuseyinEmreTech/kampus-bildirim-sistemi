---
title: Murat Yaman - Kişisel Plan
durum: Taslak
son-guncelleme: 2026-12-22
---

# Murat Yaman (@yamanmurat761) - Kişisel Plan

> **Güncel görevler (1 Kasım 2026):** [Kalan işler planı](../planlar/2026-11-01-kalan-isler.md) ve `gh issue list --assignee yamanmurat761`. Son tarih yok; sıra bağımlılığa göre. Bu dosyadaki haftalık hedefler geçmiş kayıttır.


← [Ekip ve yol haritası](../10-ekip-ve-yol-haritasi.md) · [İndeks](../00-index.md)

## Rol

**Web istemcisi.** Ayrı web uygulaması (HTML/CSS/JS) çekirdeğin REST API'sini tüketir. Ayrıca SQL/veritabanı incelemesi ve sorgu kontrolü.

## Güçlü alanlar

- C++, C#, HTML
- MariaDB (projede PostgreSQL kullanılıyor; SQL bilgisi doğrudan geçerli)

## İlk iki hafta

- [ ] Repoyu klonla, `.env.example` → `.env`, `compose.yaml` ile PostgreSQL'i çalıştır.
- [ ] [Başlangıç rehberi](00-baslangic-rehberi.md) ve [ADR-04](../adr/04-cok-dilli-web-ve-servisler.md) oku.
- [x] Web istemcisi iskeleti: giriş, token saklama, 401 yönlendirme (#90).
- [x] Bildirim listesi: kategori/durum/bina filtreleri + sayfalama (#90).
- [ ] SQL incelemesi: migration ve sorguları gözden geçir; yavaş sorgu notu çıkar.

## Sınırlar

- **Dokunulmayacak:** `packages/` (Dart çekirdek), `db/migrations/` (onaysız), `packages/app/`.
- **Yeni paket/bağımlılık:** önce issue'da sor.
- **Sır yok:** `.env`, token, gerçek öğrenci verisi commit'e girmez.

## Kayıt

- Her çalışılan gün [günlük rapor şablonu](../Templates/gunluk-rapor.md) ile `ekip/raporlar/yamanmurat/YYYY-AA-GG.md` yaz.
- Raporda **harcanan token** da yazılır ([09 Yapay zeka](../09-ai-usage.md#token-kullanımı)).

## Raporlar

- [2026-10-24](raporlar/yamanmurat/2026-10-24.md): Web istemcisi (#90, #99), #99 yapay zeka kaydı, Sonar `javascript:S7721` düzeltmesi
- [2026-11-25](raporlar/yamanmurat/2026-11-25.md): Kancalar kuruldu, PR #194 inceleme maddeleri (#176), sunucu doğrulama sınırları (#209, PR #242)
- [2026-11-26](raporlar/yamanmurat/2026-11-26.md): PR #242 Sonar kapsam düzeltmesi (#209), README mimari diyagram ve çalıştırma (#227)
- [2026-12-05](raporlar/yamanmurat/2026-12-05.md): Üç PR'da 26 Kasım inceleme maddeleri (#176, #209, #227), adım kutuları, #164 ve #229 durumu
- [2026-12-13](raporlar/yamanmurat/2026-12-13.md): Web bina süzgeci açıldı (#338), #335 ve #336 inceleme taslağı
- [2026-12-14](raporlar/yamanmurat/2026-12-14.md): Web sayfalarına CSP ve Referrer-Policy (#363), `bekliyor` etiketi anlatımı (#351), eskiyen doküman satırları (#358)
- [2026-12-15](raporlar/yamanmurat/2026-12-15.md): Katkı raporunda kendi bölümüm dolduruldu (#224, PR #374)
- [2026-12-21](raporlar/yamanmurat/2026-12-21.md): Sonar `css:S4666`: tekrar eden `.report-card` kuralı birleştirildi (#389; PR #402 ve #407 ile main'de)
