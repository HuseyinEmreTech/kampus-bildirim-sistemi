// #332: bildirim fotoğrafı yetki başlığıyla alınır. photo.js her testte ayrı yüklenir;
// dosya yoksa yalnızca bu testler kırılır, sayfanın kalanı çalışır.
import { createApiClient } from '../js/api.js';
import { createTokenStore } from '../js/token-store.js';
import { test, assertEqual, assertTrue, fakeFetch, memoryStorage } from './harness.js';

const BASE = 'http://api.test';
const PHOTO = '/files/r1/foto.jpg';
const SESSION = { accessToken: 'erisim-1', refreshToken: 'yenileme-1', user: { role: 'Staff' } };

function setup(responses) {
  const store = createTokenStore(memoryStorage());
  store.save(SESSION);
  const fetchFn = fakeFetch(responses);
  const client = createApiClient({ baseUrl: BASE, store, fetchFn });
  const box = document.createElement('div');
  const img = document.createElement('img');
  box.append(img);
  return { client, fetchFn, box, img };
}

test('photoRequestSendsBearer', async () => {
  const { showPhoto } = await import('../js/photo.js');
  const { client, fetchFn, img } = setup([
    { status: 401, body: { error: { code: 'UNAUTHORIZED' } } },
    { status: 200, body: { ...SESSION, accessToken: 'erisim-2' } },
    { status: 200, body: 'resim' },
  ]);
  await showPhoto(img, PHOTO, client);
  assertEqual(fetchFn.calls[0].url, `${BASE}${PHOTO}`);
  assertEqual(fetchFn.calls[0].options.headers.Authorization, 'Bearer erisim-1');
  // 401'de oturum yenilenir ve fotoğraf yeni belirteçle tekrar istenir.
  assertEqual(fetchFn.calls[2].options.headers.Authorization, 'Bearer erisim-2');
  assertTrue(img.src.startsWith('blob:'), `img.src blob olmalı: ${img.src}`);
});

test('photoRevokesObjectUrl', async () => {
  const { showPhoto } = await import('../js/photo.js');
  const { client, img } = setup([{ status: 200, body: 'resim' }]);
  const revoked = [];
  const revoke = URL.revokeObjectURL;
  URL.revokeObjectURL = (url) => revoked.push(url);
  try {
    await showPhoto(img, PHOTO, client);
    const url = img.src;
    assertEqual(revoked, []);
    window.dispatchEvent(new Event('pagehide'));
    // Aynı sayfada önceki testlerin fotoğrafları da bırakılır; bu testinki aranır.
    assertTrue(revoked.includes(url), `bırakılmadı: ${url}`);
  } finally {
    URL.revokeObjectURL = revoke;
  }
});

test('photoShowsErrorText', async () => {
  const { showPhoto } = await import('../js/photo.js');
  const { client, box, img } = setup([{ status: 404, body: { error: { code: 'NOT_FOUND' } } }]);
  await showPhoto(img, PHOTO, client);
  assertEqual(box.textContent, 'Fotoğraf yüklenemedi');
  assertEqual(box.querySelector('img'), null);
  assertEqual(box.querySelector('p').getAttribute('role'), 'alert');
});
