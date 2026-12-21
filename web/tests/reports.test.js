import {
  readFilters,
  totalPages,
  renderReportList,
  renderPagination,
  normalizeBuildings,
} from '../js/reports.js';
import { reportQuery } from '../js/api.js';
import { test, assertEqual, assertTrue } from './harness.js';

const REPORT = {
  reportId: 'r1',
  category: 'Ariza',
  description: 'B blok 2. kat koridor lambası yanmıyor',
  place: 'B Blok 2. kat',
  status: 'Yeni',
  createdAt: '2026-10-02T09:15:00Z',
};

test('filtreler adres çubuğundan okunur', () => {
  const filters = readFilters('?status=Cozuldu&category=Temizlik&buildingId=b2&page=3&pageSize=50');
  assertEqual(filters, { status: 'Cozuldu', category: 'Temizlik', buildingId: 'b2', page: 3, pageSize: 50 });
});

test('geçersiz filtre ve sayfa değerleri varsayılana döner', () => {
  const filters = readFilters('?status=Bilinmiyor&category=x&page=-4&pageSize=1000');
  assertEqual(filters, { status: '', category: '', buildingId: '', page: 1, pageSize: 20 });
});

test('toplam sayfa sayısı en az 1 olur', () => {
  assertEqual(totalPages(0, 20), 1);
  assertEqual(totalPages(41, 20), 3);
});

test('bina listesi sunucunun { items } biçiminden okunur', () => {
  const raw = [{ buildingId: 'b1', name: 'A Blok' }];
  assertEqual(normalizeBuildings({ items: raw }), raw);
  assertEqual(normalizeBuildings(raw), [], 'düz dizi sunucu biçimi değil');
  assertEqual(normalizeBuildings(null), []);
});

// #338: sunucu #160'tan beri buildingId süzgecini tanıyor; adresteki bina seçili kalır ve isteğe gider.
// fillBuildingFilter ayrı yüklenir; yoksa yalnızca bu test kırılır, sayfanın kalanı çalışır.
test('buildingFilterSendsBuildingId', async () => {
  const { fillBuildingFilter } = await import('../js/reports.js');
  const form = document.createElement('form');
  const select = document.createElement('select');
  select.name = 'buildingId';
  select.add(new Option('Tümü', ''));
  form.append(select);
  const buildings = [{ buildingId: 'b1', name: 'A Blok' }, { buildingId: 'b2', name: 'B Blok' }];

  assertEqual(fillBuildingFilter(select, buildings, 'b2'), 'b2');
  assertEqual(select.value, 'b2');
  const filters = { ...readFilters(''), ...Object.fromEntries(new FormData(form)) };
  assertTrue(reportQuery(filters).includes('buildingId=b2'), `sorgu: ${reportQuery(filters)}`);
});

// Adresteki bina listede yoksa süzgeç "Tümü"ye döner; olmayan bir kimlik sunucuya gönderilmez.
test('unknownBuildingFallsBackToAll', async () => {
  const { fillBuildingFilter } = await import('../js/reports.js');
  const select = document.createElement('select');
  select.add(new Option('Tümü', ''));
  assertEqual(fillBuildingFilter(select, [{ buildingId: 'b1', name: 'A Blok' }], 'yok'), '');
  assertEqual(select.value, '');
});

test('bildirimler kart olarak çizilir, etiketler Türkçedir', () => {
  const container = document.createElement('div');
  renderReportList(container, [REPORT]);
  const cards = container.querySelectorAll('.report-card');
  assertEqual(cards.length, 1);
  assertTrue(cards[0].textContent.includes('Arıza'), 'kategori etiketi');
  assertTrue(cards[0].textContent.includes('Yeni'), 'durum etiketi');
  assertTrue(cards[0].textContent.includes('B Blok 2. kat'), 'konum');
});

test('kart durum sınıfını alır', () => {
  const container = document.createElement('div');
  renderReportList(container, [
    REPORT,
    { ...REPORT, reportId: 'r9', status: 'Cozuldu' },
    { ...REPORT, reportId: 'r8', status: 'Ustlenildi' },
  ]);
  const cards = container.querySelectorAll('.report-card');
  assertTrue(cards[0].classList.contains('report-card--Yeni'), cards[0].className);
  assertTrue(cards[1].classList.contains('report-card--Cozuldu'), cards[1].className);
  assertTrue(cards[2].classList.contains('report-card--Ustlenildi'), cards[2].className);
});

// Sunucunun gerçek yanıtı (report_mapper.dart): konum düz `place` ve `buildingName` alanlarıyla gelir.
const SERVER_REPORT = {
  reportId: 'r2',
  category: 'Temizlik',
  description: 'Kütüphane girişinde çöp kutusu taşmış',
  status: 'Ustlenildi',
  place: 'Kütüphane girişi',
  buildingName: 'Kütüphane',
  photoUrl: '/files/abc.jpg',
  assigneeId: 'u9',
  createdAt: '2026-11-02T10:00:00.000Z',
};

test('sunucu biçiminde konum place alanından okunur', () => {
  const container = document.createElement('div');
  renderReportList(container, [SERVER_REPORT]);
  const meta = container.querySelector('.report-card__meta').textContent;
  assertTrue(meta.startsWith('Kütüphane girişi'), `konum: ${meta}`);
});

test('place yoksa bina adı gösterilir', () => {
  const container = document.createElement('div');
  renderReportList(container, [{ ...SERVER_REPORT, place: null }]);
  const meta = container.querySelector('.report-card__meta').textContent;
  assertTrue(meta.startsWith('Kütüphane ·'), `konum: ${meta}`);
});

test('açıklama HTML olarak yorumlanmaz', () => {
  const container = document.createElement('div');
  renderReportList(container, [{ ...REPORT, description: '<img src=x onerror=alert(1)>' }]);
  assertEqual(container.querySelectorAll('img').length, 0);
});

test('liste boşsa boş durum mesajı gösterilir', () => {
  const container = document.createElement('div');
  renderReportList(container, []);
  assertTrue(container.querySelector('.state-empty') !== null, 'boş durum öğesi olmalı');
});

test('sayfalama düğmeleri sınırda devre dışı kalır', () => {
  const container = document.createElement('nav');
  const pages = [];
  renderPagination(container, { page: 1, pageSize: 20, total: 45 }, (p) => pages.push(p));
  const [prev, next] = container.querySelectorAll('button');
  assertEqual(prev.disabled, true);
  assertEqual(next.disabled, false);
  assertTrue(container.textContent.includes('1 / 3'), 'sayfa bilgisi');
  next.click();
  assertEqual(pages, [2]);
});

// Mobil kart dili: kategori simgesi kutusu, kategori rengi ve üç parçalı ilerleme çubuğu.
test('kart kategori kutusu ve ilerleme çubuğu taşır', () => {
  const container = document.createElement('div');
  renderReportList(container, [
    REPORT,
    { ...REPORT, reportId: 'r8', category: 'Temizlik', status: 'Ustlenildi' },
    { ...REPORT, reportId: 'r9', category: 'Guvenlik', status: 'Cozuldu' },
  ]);
  const cards = container.querySelectorAll('.report-card');
  assertEqual(cards[0].dataset.category, 'Ariza');
  assertTrue(cards[0].querySelector('.category-tile'), 'kategori kutusu yok');
  assertTrue(cards[0].querySelector('.badge--cat-Ariza'), 'kategori rozeti rengi yok');
  const filled = (card) => card.querySelectorAll('.progress span.is-done').length;
  assertEqual(cards[0].querySelectorAll('.progress span').length, 3);
  assertEqual([filled(cards[0]), filled(cards[1]), filled(cards[2])], [1, 2, 3]);
});

// #395: liste kartında fotoğraf, yetkili indirmeyle (client.getBlob) küçük resim olur.
const tick = () => new Promise((resolve) => setTimeout(resolve, 20));

test('kart fotoğrafı yetkili indirmeyle küçük resim olarak gösterir', async () => {
  const asked = [];
  const client = {
    getBlob: async (path) => {
      asked.push(path);
      return { ok: true, data: new Blob(['x'], { type: 'image/png' }) };
    },
  };
  const container = document.createElement('div');
  renderReportList(container, [{ ...REPORT, photoUrl: '/files/a.png' }], undefined, client);
  await tick();
  const card = container.querySelector('.report-card');
  assertEqual(asked, ['/files/a.png']);
  assertTrue(card.querySelector('img.card-thumb').src.startsWith('blob:'), 'küçük resim blob adresi almadı');
  assertTrue(card.classList.contains('has-photo'), 'has-photo sınıfı yok');
});

test('kart fotoğrafı indirilemezse simge kutusu kalır', async () => {
  const client = { getBlob: async () => ({ ok: false, error: { status: 404 } }) };
  const container = document.createElement('div');
  renderReportList(container, [{ ...REPORT, photoUrl: '/files/yok.png' }, REPORT], undefined, client);
  await tick();
  const [withPhoto, withoutPhoto] = container.querySelectorAll('.report-card');
  for (const card of [withPhoto, withoutPhoto]) {
    assertTrue(card.querySelector('.category-tile'), 'simge kutusu yok');
    assertEqual(card.querySelector('img.card-thumb'), null);
    assertTrue(!card.classList.contains('has-photo'), 'has-photo olmamalı');
  }
  assertEqual(withPhoto.querySelector('[role="alert"]'), null);
});
