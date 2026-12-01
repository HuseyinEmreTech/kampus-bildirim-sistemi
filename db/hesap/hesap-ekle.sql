-- Canlı ortamda hesap açar (kayıt ekranı yok; demo seed'i canlıya yüklenmez).
-- Parola komut satırına yazılmaz: PAROLA ortam değişkeninden okunur (\getenv),
-- böylece kabuk geçmişinde ve süreç listesinde görünmez. Kullanım: README "Canlı ortam".
-- Değişkenler: ad, eposta, rol (Student ya da Staff); PAROLA ortamdan.
-- Bir denetim geçmezse hata verilir (çıkış kodu 3) ve hesap açılmaz.
--
-- Parola günlüğe düşmesin diye:
-- 1. Hata veren ifadenin metni (içinde parola olabilir) sunucu günlüğüne yazılmasın.
--    Bu oturumda log_min_error_statement kapatılır (süper kullanıcı gerekir; değilse betik durur).
-- 2. Parola yalnızca crypt() içinde kullanılır; hesaba yazan INSERT'e yalnızca özeti girer.
-- 3. INSERT'in kısıt hatası vermemesi için her kural INSERT'ten önce denetlenir:
--    CHECK hatası satırı (parola özetiyle) günlüğe DETAIL olarak yazardı.
\set ON_ERROR_STOP on
SET log_min_error_statement = panic;
\getenv parola PAROLA

\if :{?parola}
\else
  DO $$ BEGIN RAISE EXCEPTION 'PAROLA ortam degiskeni verilmedi; hesap acilmadi'; END $$;
\endif
\if :{?ad}
\else
  DO $$ BEGIN RAISE EXCEPTION 'ad verilmedi (-v ad=...); hesap acilmadi'; END $$;
\endif
\if :{?eposta}
\else
  DO $$ BEGIN RAISE EXCEPTION 'eposta verilmedi (-v eposta=...); hesap acilmadi'; END $$;
\endif
\if :{?rol}
\else
  DO $$ BEGIN RAISE EXCEPTION 'rol verilmedi (-v rol=Student ya da Staff); hesap acilmadi'; END $$;
\endif

-- Kurallar tablolardakiyle aynıdır (V1: ad 3-100 karakter; V5: e-posta biçimi; V3: e-posta
-- büyük/küçük harfe bakmadan tekil). Parola en az 10 karakter: seed'deki gibi kısa ve herkesin
-- bildiği parolalar canlıda kullanılmasın.
SELECT char_length(:'parola') >= 10 AS parola_yeterli,
       :'rol' IN ('Student', 'Staff') AS rol_gecerli,
       char_length(:'ad') BETWEEN 3 AND 100 AS ad_gecerli,
       lower(trim(:'eposta')) ~ '^[^@[:space:]]+@[^@[:space:]]+$'
         AND char_length(trim(:'eposta')) <= 254 AS eposta_gecerli \gset
\if :parola_yeterli
\else
  DO $$ BEGIN RAISE EXCEPTION 'Parola en az 10 karakter olmali; hesap acilmadi'; END $$;
\endif
\if :rol_gecerli
\else
  DO $$ BEGIN RAISE EXCEPTION 'rol Student ya da Staff olmali; hesap acilmadi'; END $$;
\endif
\if :ad_gecerli
\else
  DO $$ BEGIN RAISE EXCEPTION 'ad 3-100 karakter olmali; hesap acilmadi'; END $$;
\endif
\if :eposta_gecerli
\else
  DO $$ BEGIN RAISE EXCEPTION 'e-posta gecerli bir adres olmali; hesap acilmadi'; END $$;
\endif

SELECT EXISTS (SELECT 1 FROM users WHERE lower(email) = lower(trim(:'eposta'))) AS eposta_kayitli \gset
\if :eposta_kayitli
  DO $$ BEGIN RAISE EXCEPTION 'Bu e-posta zaten kayitli; hesap acilmadi'; END $$;
\endif

-- bcrypt (cost 12): seed ve sunucunun parola doğrulamasıyla aynı biçim.
CREATE EXTENSION IF NOT EXISTS pgcrypto;
SELECT crypt(:'parola', gen_salt('bf', 12)) AS ozet \gset

INSERT INTO users (full_name, email, password_hash, role)
VALUES (:'ad', lower(trim(:'eposta')), :'ozet', :'rol')
RETURNING user_id, email, role;
