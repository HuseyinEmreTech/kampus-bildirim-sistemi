// #177: görevlinin web'den üstlenme ve çözme işlemleri (USR 05, 06).
import { createApiClient } from '../js/api.js';
import * as reports from '../js/reports.js';
import { createTokenStore } from '../js/token-store.js';
import { test, assertEqual, assertTrue, fakeFetch, memoryStorage } from './harness.js';

const BASE = 'http://api.test';
/** Sunucudaki sınırla aynı (LocalFileStorage.maxPhotoSizeBytes). */
const FIVE_MB = 5 * 1024 * 1024;
const STAFF = {
  accessToken: 'erisim-1',
  refreshToken: 'yenileme-1',
  user: { userId: 'g1', fullName: 'Hakan Arslan', role: 'Staff' },
};

function setup(responses) {
  const store = createTokenStore(memoryStorage());
  store.save(STAFF);
  const fetchFn = fakeFetch(responses);
  const api = createApiClient({ baseUrl: BASE, store, fetchFn, onUnauthorized: () => {} });
  const messages = [];
  let refreshes = 0;
  const ui = {
    notify: (text, kind) => messages.push({ text, kind }),
    refresh: async () => {
      refreshes += 1;
    },
  };
  return { api, fetchFn, ui, messages, refreshCount: () => refreshes };
}

function jpeg(size = 8) {
  return new File([new Uint8Array(size)], 'sonuc.jpg', { type: 'image/jpeg' });
}

test('assign409ShowsTakenMessageAndRefreshes', async () => {
  const { api, fetchFn, ui, messages, refreshCount } = setup([
    { status: 409, body: { error: { code: 'CONFLICT', message: 'Zaten üstlenilmiş.', details: '' } } },
  ]);
  await reports.assignAndRefresh(api, 'r1', ui);
  assertEqual(fetchFn.calls[0].url, `${BASE}/api/reports/r1/assignment`);
  assertEqual(fetchFn.calls[0].options.method, 'PUT');
  assertEqual(messages, [{ text: reports.TAKEN_MESSAGE, kind: 'error' }]);
  assertEqual(refreshCount(), 1);
});

test('resolveRequiresPhoto', async () => {
  const { api, fetchFn, ui, messages, refreshCount } = setup([]);
  const result = await reports.resolveAndRefresh(api, 'r1', { photo: null, note: 'Bitti' }, ui);
  assertEqual(result.ok, false);
  assertEqual(fetchFn.calls.length, 0);
  assertEqual(messages, [{ text: 'Sonuç fotoğrafı zorunlu.', kind: 'error' }]);
  assertEqual(refreshCount(), 0);
});

test('resolveRejectsOversizedFile', async () => {
  const { api, fetchFn, ui, messages } = setup([]);
  const result = await reports.resolveAndRefresh(api, 'r1', { photo: jpeg(FIVE_MB + 1), note: '' }, ui);
  assertEqual(result.ok, false);
  assertEqual(fetchFn.calls.length, 0);
  assertEqual(messages, [{ text: 'Fotoğraf en fazla 5 MB olabilir.', kind: 'error' }]);
});

test('resolveRejectsWrongType', async () => {
  const { api, fetchFn, ui, messages } = setup([]);
  const gif = new File([new Uint8Array(8)], 'sonuc.gif', { type: 'image/gif' });
  await reports.resolveAndRefresh(api, 'r1', { photo: gif, note: '' }, ui);
  assertEqual(fetchFn.calls.length, 0);
  assertEqual(messages, [{ text: 'Fotoğraf JPEG ya da PNG olmalı.', kind: 'error' }]);
});

test('resolveSendsMultipartFields', async () => {
  const { api, fetchFn, ui, refreshCount } = setup([{ status: 200, body: { reportId: 'r1', status: 'Cozuldu' } }]);
  const photo = jpeg();
  const result = await reports.resolveAndRefresh(api, 'r1', { photo, note: '  Lamba değiştirildi.  ' }, ui);
  assertTrue(result.ok, 'çözme başarılı olmalı');
  const { url, options } = fetchFn.calls[0];
  assertEqual(url, `${BASE}/api/reports/r1/resolution`);
  assertEqual(options.method, 'PUT');
  assertTrue(options.body instanceof FormData, 'gövde FormData olmalı');
  assertTrue(options.body.get('resolutionPhoto') instanceof File, 'fotoğraf alanı');
  assertEqual(options.body.get('resolutionPhoto').name, 'sonuc.jpg');
  assertEqual(options.body.get('note'), 'Lamba değiştirildi.');
  // Sınırı (boundary) tarayıcı yazar; elle Content-Type verilirse gövde bozulur.
  assertEqual(options.headers['Content-Type'], undefined);
  assertEqual(options.headers.Authorization, 'Bearer erisim-1');
  assertEqual(refreshCount(), 1);
});

test('kartta Yeni için Üstlen, kendi üstlendiğinde Çöz formu görünür', () => {
  const base = { category: 'Ariza', description: 'Lamba yanmıyor', place: 'B Blok', createdAt: '2026-12-10T09:00:00Z' };
  const assigned = [];
  const container = document.createElement('div');
  reports.renderReportList(
    container,
    [
      { ...base, reportId: 'r1', status: 'Yeni', assigneeId: null },
      { ...base, reportId: 'r2', status: 'Ustlenildi', assigneeId: 'g1' },
      { ...base, reportId: 'r3', status: 'Ustlenildi', assigneeId: 'g2' },
      { ...base, reportId: 'r4', status: 'Cozuldu', assigneeId: 'g1' },
    ],
    { userId: 'g1', onAssign: (id) => assigned.push(id), onResolve: () => {} },
  );
  const cards = container.querySelectorAll('.report-card');
  const button = cards[0].querySelector('button');
  assertEqual(button?.textContent, 'Üstlen');
  assertTrue(cards[1].querySelector('form input[type="file"]') !== null, 'kendi üstlendiği kartta çözme formu');
  assertEqual(cards[2].querySelector('button, form'), null);
  assertEqual(cards[3].querySelector('button, form'), null);
  button.click();
  assertEqual(assigned, ['r1']);
  assertEqual(button.disabled, true);
});

// #286 incelemesi: hata yollarında düğmeler kilitli kalmasın, gerekli yerde liste yenilensin.
const CARD = { category: 'Ariza', description: 'Lamba yanmıyor', place: 'B Blok', createdAt: '2026-12-10T09:00:00Z' };

function staffCards(reports, actions) {
  const container = document.createElement('div');
  reports.renderReportList(container, [
    { ...CARD, reportId: 'r1', status: 'Yeni', assigneeId: null },
    { ...CARD, reportId: 'r2', status: 'Ustlenildi', assigneeId: 'g1' },
  ], { userId: 'g1', onAssign: async () => ({ ok: true }), onResolve: async () => ({ ok: true }), ...actions });
  return container.querySelectorAll('.report-card');
}

test('assignFailureUnlocksButton', async () => {
  const cards = staffCards(reports, { onAssign: async () => ({ ok: false, error: { status: 500 } }) });
  const button = cards[0].querySelector('button');
  button.click();
  assertEqual(button.disabled, true);
  await Promise.resolve();
  await Promise.resolve();
  assertEqual(button.disabled, false);
});

test('assignNetworkErrorKeepsListAsIs', async () => {
  const { api, ui, messages, refreshCount } = setup([{ status: 503, body: { error: { code: 'X', message: 'Sunucuya ulaşılamadı.', details: '' } } }]);
  const result = await reports.assignAndRefresh(api, 'r1', ui);
  assertEqual(result.ok, false);
  assertEqual(messages, [{ text: 'Sunucuya ulaşılamadı.', kind: 'error' }]);
  assertEqual(refreshCount(), 0);
});

test('resolveLocksButtonWhileSending', async () => {
  let finish;
  const cards = staffCards(reports, { onResolve: () => new Promise((resolve) => (finish = resolve)) });
  // requestSubmit yalnız sayfaya bağlı formda submit olayı üretir.
  document.body.append(cards[1]);
  const form = cards[1].querySelector('form');
  const submit = form.querySelector('button[type="submit"]');
  form.requestSubmit();
  assertEqual(submit.disabled, true);
  finish({ ok: false, error: { status: 400 } });
  await Promise.resolve();
  await Promise.resolve();
  assertEqual(submit.disabled, false);
  cards[1].remove();
});

test('resolveConflictRefreshesList', async () => {
  const { api, ui, messages, refreshCount } = setup([
    { status: 409, body: { error: { code: 'INVALID_TRANSITION', message: 'Bildirimin şu anki durumunda bu işlem yapılamaz.', details: '' } } },
  ]);
  await reports.resolveAndRefresh(api, 'r1', { photo: jpeg(), note: '' }, ui);
  assertEqual(messages, [{ text: 'Bildirimin şu anki durumunda bu işlem yapılamaz.', kind: 'error' }]);
  assertEqual(refreshCount(), 1);
});

test('resolveForbiddenRefreshesList', async () => {
  const { api, ui, refreshCount } = setup([
    { status: 403, body: { error: { code: 'FORBIDDEN', message: 'Bu işlem için yetkiniz yok.', details: '' } } },
  ]);
  await reports.resolveAndRefresh(api, 'r1', { photo: jpeg(), note: '' }, ui);
  assertEqual(refreshCount(), 1);
});

test('errorNoticeIsAnnouncedAsAlert', () => {
  const notice = document.createElement('p');
  reports.showNotice(notice, 'Sonuç fotoğrafı zorunlu.', 'error');
  assertEqual(notice.textContent, 'Sonuç fotoğrafı zorunlu.');
  assertEqual(notice.getAttribute('role'), 'alert');
  assertEqual(notice.className, 'notice notice--error');
  reports.showNotice(notice, 'Bildirim çözüldü.', 'success');
  assertEqual(notice.getAttribute('role'), 'status');
});

test('resolveServerErrorKeepsList', async () => {
  const { api, ui, messages, refreshCount } = setup([
    { status: 500, body: { error: { code: 'INTERNAL', message: 'Sunucu hatası.', details: '' } } },
  ]);
  await reports.resolveAndRefresh(api, 'r1', { photo: jpeg(), note: '' }, ui);
  assertEqual(messages, [{ text: 'Sunucu hatası.', kind: 'error' }]);
  assertEqual(refreshCount(), 0);
});

test('reportsPageNoticeIsOutputElement', async () => {
  const response = await fetch('../reports.html');
  const page = new DOMParser().parseFromString(await response.text(), 'text/html');
  const notice = page.getElementById('mesaj');
  assertEqual(notice?.tagName, 'OUTPUT');
  assertEqual(notice.getAttribute('role'), null);
});
