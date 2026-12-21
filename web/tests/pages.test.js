// #299: sayfa betikleri (login-page, reports-page, session). Betikler yüklenir yüklenmez
// çalıştığı için gerçek sayfa, sahte fetch'li gizli bir çerçevede açılır.
import { createTokenStore } from '../js/token-store.js';
import { test, assertEqual, assertTrue } from './harness.js';

const WAIT_STEPS = 200;
const WAIT_MS = 10;
const STAFF = {
  accessToken: 'erisim-1',
  refreshToken: 'yenileme-1',
  user: { userId: 'g1', fullName: 'Hakan Arslan', role: 'Staff' },
};
const REPORT = {
  reportId: 'r1',
  category: 'Ariza',
  status: 'Yeni',
  description: 'Lamba yanmıyor',
  place: 'B Blok',
  createdAt: '2026-10-15T09:15:00.000Z',
};
const PAGE = { items: [REPORT], page: 1, pageSize: 20, total: 45 };
const BUILDINGS = { items: [{ buildingId: 'b1', name: 'B Blok' }] };

async function until(condition, what) {
  for (let step = 0; step < WAIT_STEPS; step += 1) {
    if (condition()) return;
    await new Promise((resolve) => setTimeout(resolve, WAIT_MS));
  }
  throw new Error(`Beklenen olmadı: ${what}`);
}

/** Betik ya da sayfa yüklenmezse paket asılı kalmasın, test kırmızı olsun. */
function within(promise, what) {
  const limit = new Promise((_, reject) =>
    setTimeout(() => reject(new Error(`Yüklenmedi: ${what}`)), WAIT_STEPS * WAIT_MS),
  );
  return Promise.race([promise, limit]);
}

/** Adrese göre yanıt veren sahte fetch; `answers` anahtarı "METHOD yol" biçimindedir. */
function routes(answers, calls) {
  return async (url, options = {}) => {
    const { pathname, search } = new URL(url);
    calls.push({ path: pathname, search, method: options.method ?? 'GET', body: options.body });
    const answer = answers[`${options.method ?? 'GET'} ${pathname}`];
    if (!answer) throw new TypeError('ağ yok');
    return new Response(answer.body === undefined ? null : JSON.stringify(answer.body), {
      status: answer.status,
      headers: { 'Content-Type': 'application/json' },
    });
  };
}

/** `page` sayfasının gövdesini çerçeveye kopyalayıp `script` modülünü orada çalıştırır. */
async function open(page, script, { answers = {}, session, query = '' } = {}) {
  sessionStorage.clear();
  if (session) createTokenStore().save(session);
  const html = await (await fetch(`../${page}`)).text();
  const source = new DOMParser().parseFromString(html, 'text/html');
  const frame = document.createElement('iframe');
  frame.hidden = true;
  const loaded = () => new Promise((resolve) => frame.addEventListener('load', resolve, { once: true }));
  const first = loaded();
  frame.src = `frame.html${query}`;
  document.body.append(frame);
  await within(first, page);
  const win = frame.contentWindow;
  const doc = frame.contentDocument;
  const calls = [];
  win.fetch = routes(answers, calls);
  for (const node of source.body.children) {
    if (node.tagName !== 'SCRIPT') doc.body.append(doc.importNode(node, true));
  }
  // Yönlendirme, betik eklenmeden önce dinlenmeye başlar.
  const navigation = loaded();
  const element = doc.createElement('script');
  element.type = 'module';
  element.src = script;
  const ran = new Promise((resolve) => element.addEventListener('load', resolve, { once: true }));
  doc.body.append(element);
  await within(ran, script);
  return {
    doc,
    win,
    calls,
    /** Çerçeve başka sayfaya gidince gidilen adres. */
    async destination() {
      await within(navigation, 'yönlendirme');
      return new URL(frame.contentWindow.location.href);
    },
    close() {
      frame.remove();
      sessionStorage.clear();
    },
  };
}

const login = (options) => open('index.html', 'js/login-page.js', options);
const reportsPage = (options) => open('reports.html', 'js/reports-page.js', { session: STAFF, ...options });

function submitLogin({ doc, win }, email, password) {
  doc.getElementById('email').value = email;
  doc.getElementById('password').value = password;
  doc.getElementById('giris-formu').dispatchEvent(new win.Event('submit', { cancelable: true }));
}

const errorText = ({ doc }) => doc.getElementById('giris-hatasi').textContent;

test('loginPageRequiresEmailAndPassword', async () => {
  const page = await login();
  submitLogin(page, '', '');
  assertEqual(errorText(page), 'E-posta ve parola gerekli.');
  assertEqual(page.calls.length, 0);
  page.close();
});

test('loginPageShowsInvalidCredentialsAndNetworkError', async () => {
  const page = await login({
    answers: { 'POST /api/auth/login': { status: 401, body: { error: { code: 'INVALID_CREDENTIALS' } } } },
  });
  submitLogin(page, 'g@ornek.edu', 'yanlis');
  await until(() => errorText(page) !== '', 'hata mesajı');
  assertEqual(errorText(page), 'E-posta veya parola hatalı.');
  // İstemci fetch'i sayfa açılırken alır; ağ hatası ayrı bir sayfada sınanır.
  page.close();
  const offline = await login();
  submitLogin(offline, 'g@ornek.edu', 'parola');
  await until(() => errorText(offline) !== '', 'ağ hatası mesajı');
  assertTrue(errorText(offline).startsWith('Sunucuya ulaşılamadı.'));
  offline.close();
});

test('loginPageGoesToReportsAfterSuccess', async () => {
  const page = await login({ answers: { 'POST /api/auth/login': { status: 200, body: STAFF } } });
  submitLogin(page, 'g@ornek.edu', 'parola');
  assertTrue((await page.destination()).pathname.endsWith('/reports.html'));
  page.close();
});

test('loginPageRedirectsWhenAlreadySignedIn', async () => {
  // İkinci adreste "reports.html" geçiyor: yalnızca baştan eşleşme dış siteyi engeller.
  for (const next of ['https://kotu.test', 'https://kotu.test/reports.html']) {
    const page = await login({ session: STAFF, query: `?next=${next}` });
    const target = await page.destination();
    assertEqual(target.origin, location.origin);
    assertTrue(target.pathname.endsWith('/reports.html'));
    page.close();
  }
});

test('reportsPageWithoutSessionGoesToLogin', async () => {
  const page = await reportsPage({ session: null });
  const target = await page.destination();
  assertTrue(target.pathname.endsWith('/index.html'));
  assertTrue(target.searchParams.has('next'));
  page.close();
});

test('reportsPageListsFiltersPagesAndAssigns', async () => {
  const page = await reportsPage({
    answers: {
      'GET /api/buildings': { status: 200, body: BUILDINGS },
      'GET /api/reports': { status: 200, body: PAGE },
      'PUT /api/reports/r1/assignment': { status: 200, body: {} },
    },
  });
  const { doc, win, calls } = page;
  const lists = () => calls.filter((call) => call.path === '/api/reports');
  await until(() => doc.querySelector('.report-card'), 'liste');
  assertEqual(doc.getElementById('kullanici').textContent, 'Hakan Arslan');

  doc.querySelector('.report-card button').click();
  await until(() => lists().length === 2, 'üstlendikten sonra yenileme');
  await until(() => doc.getElementById('mesaj').textContent !== '', 'bildirim');
  assertEqual(doc.getElementById('mesaj').textContent, 'Bildirimi üstlendin.');

  await until(() => doc.querySelector('.pagination button:last-child'), 'sayfalama');
  doc.querySelector('.pagination button:last-child').click();
  await until(() => lists().length === 3, 'sonraki sayfa');
  assertTrue(lists()[2].search.includes('page=2'));

  const status = doc.querySelector('select[name="status"]');
  status.value = 'Yeni';
  status.dispatchEvent(new win.Event('change', { bubbles: true }));
  await until(() => lists().length === 4, 'süzme');
  assertTrue(lists()[3].search.includes('status=Yeni'));
  assertTrue(lists()[3].search.includes('page=1'));
  page.close();
});

test('reportsPageSendsResolvePhoto', async () => {
  const mine = { ...REPORT, status: 'Ustlenildi', assigneeId: 'g1' };
  const page = await reportsPage({
    answers: {
      'GET /api/reports': { status: 200, body: { ...PAGE, items: [mine], total: 1 } },
      'PUT /api/reports/r1/resolution': { status: 200, body: {} },
    },
  });
  await until(() => page.doc.querySelector('.resolve-form'), 'çözme formu');
  page.doc.querySelector('.resolve-form button').click();
  await until(() => page.doc.getElementById('mesaj').textContent !== '', 'uyarı');
  const message = () => page.doc.getElementById('mesaj').textContent;
  assertEqual(message(), 'Sonuç fotoğrafı zorunlu.');
  const puts = () => page.calls.filter((call) => call.method === 'PUT');
  assertEqual(puts().length, 0);

  const { win, doc } = page;
  const files = new win.DataTransfer();
  files.items.add(new win.File(['x'], 'sonuc.jpg', { type: 'image/jpeg' }));
  doc.querySelector('.resolve-form input[type="file"]').files = files.files;
  doc.querySelector('.resolve-form button').click();
  await until(() => message() === 'Bildirim çözüldü.', 'çözüldü bildirimi');
  assertEqual(puts()[0].path, '/api/reports/r1/resolution');
  assertEqual(puts()[0].body.get('resolutionPhoto').name, 'sonuc.jpg');
  page.close();
});

test('reportsPageShowsForbiddenAndNetworkErrors', async () => {
  const forbidden = await reportsPage({
    answers: { 'GET /api/reports': { status: 403, body: { error: { code: 'FORBIDDEN' } } } },
  });
  await until(() => forbidden.doc.querySelector('.state-error'), 'hata kutusu');
  assertEqual(forbidden.doc.querySelector('.state-error').textContent, 'Bu liste yalnızca görevliler içindir.');
  forbidden.close();

  const offline = await reportsPage();
  await until(() => offline.doc.querySelector('.state-error'), 'ağ hatası kutusu');
  assertTrue(offline.doc.querySelector('.state-error').textContent.startsWith('Sunucuya ulaşılamadı.'));
  offline.close();
});

test('reportsPageLogoutGoesToLogin', async () => {
  const student = { ...STAFF, user: { ...STAFF.user, role: 'Student' } };
  const page = await reportsPage({
    session: student,
    answers: {
      'GET /api/reports': { status: 200, body: PAGE },
      'POST /api/auth/logout': { status: 204 },
    },
  });
  await until(() => page.doc.querySelector('.report-card'), 'liste');
  // Görevli olmayan oturumda kartta işlem düğmesi yok.
  assertEqual(page.doc.querySelector('.report-card button'), null);
  page.doc.getElementById('cikis').click();
  assertTrue((await page.destination()).pathname.endsWith('/index.html'));
  page.close();
});

// #178: bildirim detayı.
const DETAIL = {
  reportId: 'r1',
  category: 'Ariza',
  status: 'Cozuldu',
  description: 'Lamba yanmıyor',
  place: null,
  buildingName: 'B Blok',
  photoUrl: '/files/r1/once.jpg',
  createdAt: '2026-10-15T09:15:00.000Z',
  history: [
    { status: 'Yeni', changedAt: '2026-10-15T09:15:00.000Z', note: null },
    { status: 'Ustlenildi', changedAt: '2026-10-15T10:00:00.000Z', note: null },
    { status: 'Cozuldu', changedAt: '2026-10-15T11:00:00.000Z', note: 'Ampul değişti' },
  ],
  resolutionPhotoUrl: '/files/r1/sonra.jpg',
  resolutionNote: 'Ampul değişti',
};

const detailPage = (report, status = 200) =>
  open('detail.html', 'js/detail-page.js', {
    session: STAFF,
    query: '?id=r1',
    answers: {
      'GET /api/reports/r1': { status, body: report },
      'GET /files/r1/once.jpg': { status: 200, body: 'once' },
      'GET /files/r1/sonra.jpg': { status: 200, body: 'sonra' },
    },
  });

const fileCalls = ({ calls }) => calls.map((call) => call.path).filter((path) => path.startsWith('/files/'));

test('detailRendersHistory', async () => {
  const page = await detailPage(DETAIL);
  const { doc } = page;
  await until(() => doc.querySelector('.history li'), 'durum geçmişi');
  const rows = [...doc.querySelectorAll('.history li')].map((li) => li.textContent);
  assertEqual(rows.length, 3);
  assertTrue(rows[0].startsWith('Yeni'), rows[0]);
  assertTrue(rows[2].startsWith('Çözüldü') && rows[2].includes('Ampul değişti'), rows[2]);
  const text = doc.getElementById('detay').textContent;
  for (const expected of ['Lamba yanmıyor', 'Arıza', 'B Blok', 'Çözüm notu: Ampul değişti']) {
    assertTrue(text.includes(expected), `eksik: ${expected}`);
  }
  assertEqual(doc.querySelector('[data-photo]').dataset.photo, '/files/r1/once.jpg');
  assertEqual(doc.querySelector('[data-resolution-photo]').dataset.resolutionPhoto, '/files/r1/sonra.jpg');
  page.close();
});

// #403: iki fotoğraf aynı satırda (önce / sonra) ve etiketli.
test('detailPhotosShareARowWithLabels', async () => {
  const page = await detailPage(DETAIL);
  const { doc } = page;
  await until(() => doc.querySelector('.detail-photos'), 'fotoğraf satırı');
  const row = doc.querySelector('.detail-photos');
  assertTrue(row.querySelector('[data-photo]') && row.querySelector('[data-resolution-photo]'), 'iki fotoğraf aynı kapta değil');
  const labels = [...row.querySelectorAll('figcaption')].map((caption) => caption.textContent);
  assertEqual(labels, ['Bildirim', 'Çözüm']);
  page.close();
});

test('detailLabelsOnlyReportPhotoUntilSolved', async () => {
  const open = { ...DETAIL, status: 'Ustlenildi', resolutionPhotoUrl: null, resolutionNote: null };
  const page = await detailPage(open);
  const { doc } = page;
  await until(() => doc.querySelector('.detail-photos'), 'fotoğraf satırı');
  const labels = [...doc.querySelectorAll('.detail-photos figcaption')].map((caption) => caption.textContent);
  assertEqual(labels, ['Bildirim']);
  page.close();
});

test('detailCardHasStatusClass', async () => {
  const page = await detailPage(DETAIL);
  await until(() => page.doc.querySelector('#detay .report-card'), 'detay kartı');
  assertTrue(page.doc.querySelector('#detay .report-card').classList.contains('report-card--Cozuldu'));
  page.close();
});

test('detailEscapesDescription', async () => {
  const attack = '<img src=x onerror="window.sizdi=1">';
  const noPhotos = { photoUrl: null, resolutionPhotoUrl: null };
  const page = await detailPage({ ...DETAIL, ...noPhotos, description: attack, resolutionNote: attack });
  await until(() => page.doc.querySelector('.history li'), 'detay');
  assertEqual(page.doc.querySelector('#detay img'), null);
  assertTrue(page.doc.getElementById('detay').textContent.includes(attack));
  page.close();
});

// #332: fotoğraflar yetki başlığıyla indirilip blob adresiyle gösterilir.
test('detailShowsReportAndResolutionPhotos', async () => {
  const page = await detailPage(DETAIL);
  const shown = () => [...page.doc.querySelectorAll('#detay img[src^="blob:"]')];
  await until(() => shown().length === 2, 'iki fotoğraf');
  assertEqual(shown().map((img) => img.alt).join(', '), 'Bildirim fotoğrafı, Sonuç fotoğrafı');
  assertEqual(fileCalls(page).sort().join(' '), '/files/r1/once.jpg /files/r1/sonra.jpg');
  page.close();
});

test('detailHidesResolutionPhotoUntilSolved', async () => {
  const page = await detailPage({ ...DETAIL, status: 'Ustlenildi' });
  await until(() => page.doc.querySelector('#detay img[src^="blob:"]'), 'bildirim fotoğrafı');
  assertEqual(page.doc.querySelectorAll('#detay img').length, 1);
  assertEqual(fileCalls(page).join(' '), '/files/r1/once.jpg');
  page.close();
});

test('detailShowsNotFound', async () => {
  const page = await detailPage({ error: { code: 'NOT_FOUND', message: 'yok' } }, 404);
  await until(() => page.doc.querySelector('.state-error'), 'hata kutusu');
  assertEqual(page.doc.querySelector('.state-error').textContent, 'Bildirim bulunamadı.');
  page.close();
});

test('reportsPageCardLinksToDetail', async () => {
  const page = await reportsPage({ answers: { 'GET /api/reports': { status: 200, body: PAGE } } });
  await until(() => page.doc.querySelector('.report-card'), 'liste');
  assertEqual(page.doc.querySelector('.report-card a')?.getAttribute('href'), 'detail.html?id=r1');
  page.close();
});
