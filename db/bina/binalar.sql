-- Canlı kurulum için yalnızca 5 bina ekler; hesap veya bildirim eklemez.
-- Koordinatlar örnektir, gerçek kampüs sınırı doğrulanmamıştır.
-- İki kez çalıştırmak güvenlidir: var olan bina kimlikleri atlanır.

BEGIN;

INSERT INTO buildings (building_id, name, latitude, longitude) VALUES
  ('b0000000-0000-4000-8000-000000000001', 'A Blok', 36.5865, 36.1735),
  ('b0000000-0000-4000-8000-000000000002', 'B Blok', 36.5871, 36.1742),
  ('b0000000-0000-4000-8000-000000000003', 'Kütüphane', 36.5878, 36.1750),
  ('b0000000-0000-4000-8000-000000000004', 'Yemekhane', 36.5860, 36.1748),
  ('b0000000-0000-4000-8000-000000000005', 'Spor Salonu', 36.5884, 36.1738)
ON CONFLICT DO NOTHING;

COMMIT;
