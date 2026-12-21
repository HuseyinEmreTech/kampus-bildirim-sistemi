// #368: arayüz düzeni. Stil dosyası ve sayfa iskeletleri, tarayıcının kendi
// CSS ayrıştırıcısıyla okunur; kural yoksa test kırmızı olur.
import { test, assertTrue, assertEqual } from './harness.js';

async function selectors() {
  const sheet = new CSSStyleSheet();
  sheet.replaceSync(await (await fetch('../css/style.css')).text());
  const found = [];
  const walk = (rules) => {
    for (const rule of rules) {
      if (rule.selectorText) found.push(...rule.selectorText.split(',').map((part) => part.trim()));
      if (rule.cssRules) walk(rule.cssRules);
    }
  };
  walk(sheet.cssRules);
  return found;
}

async function page(name) {
  const html = await (await fetch(`../${name}`)).text();
  return new DOMParser().parseFromString(html, 'text/html');
}

test('durum geçmişi ve kart şeridi stilleri tanımlı', async () => {
  const found = await selectors();
  for (const wanted of ['.history', '.history li', '.report-card--Yeni', '.report-card--Ustlenildi', '.report-card--Cozuldu']) {
    assertTrue(found.includes(wanted), `stil yok: ${wanted}`);
  }
  assertTrue(found.some((selector) => selector.includes(':focus-visible')), 'odak stili yok');
});

test('üst çubukta Bildirimler bağlantısı var', async () => {
  for (const name of ['reports.html', 'detail.html']) {
    const link = (await page(name)).querySelector('.topbar nav a[href="reports.html"]');
    assertTrue(link, `${name}: Bildirimler bağlantısı yok`);
    assertEqual(link.textContent.trim(), 'Bildirimler');
  }
  const current = (await page('reports.html')).querySelector('.topbar nav a[aria-current="page"]');
  assertTrue(current, 'listede aria-current yok');
});

// Mobil uygulamayla aynı görünüm: renkler, yuvarlak köşeler, durum hapları, giriş ekranı.
async function css() {
  return (await fetch('../css/style.css')).text();
}

test('mobil renk paleti ve köşe yarıçapları tanımlı', async () => {
  const text = (await css()).toLowerCase();
  for (const wanted of ['#2f5bff', '#1e3ab8', '#f5f7fc', '#ffab1f', '#22c55e', '#0b1020', '--radius-card: 24px', '--radius-control: 16px']) {
    assertTrue(text.includes(wanted), `stilde yok: ${wanted}`);
  }
});

test('durum rozetleri dolgulu hap biçiminde', async () => {
  const found = await selectors();
  for (const wanted of ['.badge--Yeni', '.badge--Ustlenildi', '.badge--Cozuldu']) {
    assertTrue(found.includes(wanted), `stil yok: ${wanted}`);
  }
  assertTrue(/\.badge\s*\{[^}]*background/.test(await css()), 'rozetin dolgusu yok');
});

test('giriş ekranı mobildeki gibi logolu ve karşılama başlıklı', async () => {
  const doc = await page('index.html');
  assertTrue(doc.querySelector('.login-logo'), 'logo yok');
  assertEqual(doc.querySelector('.login-card h1').textContent.trim(), 'Hoş geldiniz');
  assertEqual(doc.querySelector('.login-title').textContent.trim(), 'Kampüs Bildirim');
});

test('kategori kutusu, ilerleme çubuğu ve zaman çizelgesi renkleri tanımlı', async () => {
  const found = await selectors();
  for (const wanted of ['.category-tile', '.progress', '.progress span.is-done', '.history li.history--Cozuldu']) {
    assertTrue(found.includes(wanted), `stil yok: ${wanted}`);
  }
});

// #389 (Sonar css:S4666): kart şeridi ayrı bir `.report-card` kuralında tekrar tanımlanmaz,
// kartın ilk kuralındadır.
test('kart şeridi ilk .report-card kuralında', async () => {
  const sheet = new CSSStyleSheet();
  sheet.replaceSync(await css());
  const cards = [...sheet.cssRules].filter((rule) => rule.selectorText === '.report-card');
  assertTrue(cards.length > 0, '.report-card kuralı yok');
  assertEqual(cards[0].style.borderLeftWidth, '4px');
  assertEqual(cards[0].style.display, 'flex');
  assertTrue(!cards.slice(1).some((rule) => rule.style.borderLeftWidth === '4px'), 'şerit ikinci kez tanımlı');
});

// #399: canlıdaki CSP (img-src 'self' blob:) gömülü data: resimleri engeller.
test('stil dosyası CSP nedeniyle data: adresi kullanmaz', async () => {
  assertTrue(!(await css()).includes('data:'), 'style.css içinde data: adresi var');
});
