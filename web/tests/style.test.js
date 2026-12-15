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
