// Bildirim listesinin saf yardımcıları ve DOM çizimi. Metinler her zaman textContent ile yazılır (XSS yok).

import { DEFAULT_PAGE_SIZE, MAX_NOTE_CHARS, MAX_PAGE_SIZE, MAX_PHOTO_BYTES, MAX_PHOTO_MB, PHOTO_TYPES } from './config.js';
import { showThumbnail } from './photo.js';

/** API değeri -> ekranda görünen etiket (05-api-design parametreleri). */
export const STATUS_LABELS = { Yeni: 'Yeni', Ustlenildi: 'Üstlenildi', Cozuldu: 'Çözüldü' };
export const CATEGORY_LABELS = { Ariza: 'Arıza', Temizlik: 'Temizlik', Guvenlik: 'Güvenlik', Diger: 'Diğer' };

const DATE_FORMAT = new Intl.DateTimeFormat('tr-TR', { dateStyle: 'medium', timeStyle: 'short' });

export function formatDate(value) {
  return DATE_FORMAT.format(new Date(value));
}

function positiveInt(value, fallback, max = Number.MAX_SAFE_INTEGER) {
  const number = Number(value);
  if (!Number.isInteger(number) || number < 1 || number > max) return fallback;
  return number;
}

function oneOf(value, labels) {
  return Object.hasOwn(labels, value) ? value : '';
}

/** Adres çubuğundaki sorgudan geçerli filtreleri okur; geçersiz değerler varsayılana döner. */
export function readFilters(search) {
  const params = new URLSearchParams(search);
  return {
    status: oneOf(params.get('status'), STATUS_LABELS),
    category: oneOf(params.get('category'), CATEGORY_LABELS),
    buildingId: params.get('buildingId') ?? '',
    page: positiveInt(params.get('page'), 1),
    pageSize: positiveInt(params.get('pageSize'), DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE),
  };
}

export function totalPages(total, pageSize) {
  return Math.max(1, Math.ceil(total / pageSize));
}

/** /api/buildings yanıtı { items } biçimindedir (building_endpoints.dart). */
export function normalizeBuildings(data) {
  return Array.isArray(data?.items) ? data.items : [];
}

/**
 * Bina seçeneklerini ekler ve adresten gelen binayı seçili gösterir (#338).
 * Bina listede yoksa "Tümü" kalır; dönen değer isteğe gidecek `buildingId`'dir.
 */
export function fillBuildingFilter(select, buildings, selectedId) {
  for (const building of buildings) select.add(new Option(building.name, building.buildingId));
  select.value = selectedId;
  if (select.value !== selectedId) select.value = '';
  return select.value;
}

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

/** Sunucu konumu düz `place` ve `buildingName` alanlarıyla gönderir (report_mapper.dart). */
function placeOf(report) {
  return report.place || report.buildingName || 'Konum belirtilmemiş';
}

/** Üstlenme 409 dönünce (başkası önce üstlendi, Rule 02) gösterilen mesaj. */
export const TAKEN_MESSAGE = 'Bu bildirimi başka bir görevli üstlendi; liste yenilendi.';

/** Çözme bu durumlarla reddedilince liste güncel değildir (Rule 03, geçersiz geçiş). */
const REFRESH_ON_RESOLVE_ERROR = new Set([403, 409]);

/** Sonuç mesajı; hata ekran okuyucuya hemen okunsun diye role="alert". */
export function showNotice(element, text, kind) {
  element.textContent = text;
  element.className = `notice notice--${kind}`;
  element.setAttribute('role', kind === 'error' ? 'alert' : 'status');
}

/** Çözüm fotoğrafının istemci denetimi; sorun yoksa null. Sunucu yine kendisi denetler. */
export function photoProblem(file) {
  if (!file) return 'Sonuç fotoğrafı zorunlu.';
  if (!PHOTO_TYPES.includes(file.type)) return 'Fotoğraf JPEG ya da PNG olmalı.';
  if (file.size > MAX_PHOTO_BYTES) return `Fotoğraf en fazla ${MAX_PHOTO_MB} MB olabilir.`;
  return null;
}

/** Üstlen: başarıda ve 409'da liste yenilenir; diğer hatada liste olduğu gibi kalır. */
export async function assignAndRefresh(api, reportId, { notify, refresh }) {
  const result = await api.assignReport(reportId);
  if (result.ok) {
    notify('Bildirimi üstlendin.', 'success');
  } else if (result.error.status === 409) {
    notify(TAKEN_MESSAGE, 'error');
  } else {
    notify(result.error.message, 'error');
    return result;
  }
  await refresh();
  return result;
}

/** Çöz: fotoğraf istemcide denetlenir, geçmezse istek atılmaz. */
export async function resolveAndRefresh(api, reportId, { photo, note }, { notify, refresh }) {
  const problem = photoProblem(photo);
  if (problem) {
    notify(problem, 'error');
    return { ok: false, error: { status: 0, code: 'VALIDATION_ERROR', message: problem } };
  }
  const result = await api.resolveReport(reportId, photo, note.trim());
  if (!result.ok) {
    notify(result.error.message, 'error');
    // 403/409: bildirim başkasına geçmiş ya da durumu değişmiş; güncel listeyi göster.
    if (REFRESH_ON_RESOLVE_ERROR.has(result.error.status)) await refresh();
    return result;
  }
  notify('Bildirim çözüldü.', 'success');
  await refresh();
  return result;
}

function assignButton(report, actions) {
  const button = element('button', 'button button--primary', 'Üstlen');
  button.type = 'button';
  button.addEventListener('click', async () => {
    button.disabled = true;
    const result = await actions.onAssign(report.reportId);
    // Başarıda ve 409'da liste yeniden çizilir; diğer hatada düğme yeniden denenebilsin.
    if (!result?.ok) button.disabled = false;
  });
  return button;
}

function resolveForm(report, actions) {
  const form = element('form', 'resolve-form');
  const photoLabel = element('label', '', `Sonuç fotoğrafı (JPEG/PNG, en fazla ${MAX_PHOTO_MB} MB)`);
  const photo = element('input');
  photo.type = 'file';
  photo.name = 'resolutionPhoto';
  photo.accept = PHOTO_TYPES.join(',');
  photoLabel.append(photo);
  const noteLabel = element('label', '', 'Not (isteğe bağlı)');
  const note = element('textarea');
  note.name = 'note';
  note.maxLength = MAX_NOTE_CHARS;
  noteLabel.append(note);
  const submit = element('button', 'button button--primary', 'Çöz');
  submit.type = 'submit';
  form.append(photoLabel, noteLabel, submit);
  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    // Çift tıklamada iki istek gitmesin; sonuç gelene kadar düğme kilitli.
    submit.disabled = true;
    const result = await actions.onResolve(report.reportId, { photo: photo.files[0] ?? null, note: note.value });
    if (!result?.ok) submit.disabled = false;
  });
  return form;
}

/** Duruma ve üstlenene göre kartın işlemi: Yeni -> Üstlen, kendi üstlendiği -> Çöz formu. */
function actionFor(report, actions) {
  if (!actions) return null;
  if (report.status === 'Yeni') return assignButton(report, actions);
  if (report.status === 'Ustlenildi' && report.assigneeId === actions.userId) return resolveForm(report, actions);
  return null;
}

const PROGRESS_STEPS = { Yeni: 1, Ustlenildi: 2, Cozuldu: 3 };

/** Mobildeki gibi üç parçalı ilerleme çubuğu: Yeni 1, Üstlenildi 2, Çözüldü 3 parça dolu. */
export function progressBar(status) {
  const bar = element('div', 'progress');
  bar.setAttribute('aria-hidden', 'true');
  const done = PROGRESS_STEPS[status] ?? 0;
  for (let step = 1; step <= 3; step += 1) bar.append(element('span', step <= done ? 'is-done' : ''));
  return bar;
}

/** Kategoriye özel renkli simge kutusu (renk ve simge stil dosyasında). */
export function categoryTile() {
  const tile = element('span', 'category-tile');
  tile.setAttribute('aria-hidden', 'true');
  return tile;
}

/** Kategori ve durum rozetleri; kategori rozeti kategori rengini taşır. */
export function badgeRow(report) {
  const header = element('header', 'report-card__header');
  header.append(
    element('span', `badge badge--category badge--cat-${report.category}`, CATEGORY_LABELS[report.category] ?? report.category),
    element('span', `badge badge--status badge--${report.status}`, STATUS_LABELS[report.status] ?? report.status),
  );
  return header;
}

function reportCard(report, actions, photoClient) {
  const card = element('article', `report-card report-card--${report.status}`);
  card.dataset.category = report.category;
  const meta = element('p', 'report-card__meta');
  meta.textContent = `${placeOf(report)} · ${formatDate(report.createdAt)}`;
  const link = element('a', '', 'Ayrıntı');
  link.href = `detail.html?id=${encodeURIComponent(report.reportId)}`;
  card.append(categoryTile());
  if (photoClient && report.photoUrl) {
    const thumb = element('img', 'card-thumb');
    thumb.alt = 'Bildirim fotoğrafı';
    card.append(thumb);
    void showThumbnail(thumb, report.photoUrl, photoClient, () => card.classList.add('has-photo'));
  }
  card.append(badgeRow(report), element('p', 'report-card__text', report.description), meta, progressBar(report.status), link);
  const action = actionFor(report, actions);
  if (action) card.append(action);
  return card;
}

/**
 * Bildirim kartlarını çizer; liste boşsa boş durum mesajı gösterir.
 * `actions` verilirse ({ userId, onAssign, onResolve }) kartlara görevli işlemleri eklenir.
 * `photoClient` ({ getBlob }) verilirse fotoğraflı kartlara küçük resim yüklenir (#395).
 */
export function renderReportList(container, reports, actions, photoClient) {
  if (reports.length === 0) {
    renderState(container, 'empty', 'Bu filtrelere uyan bildirim yok.');
    return;
  }
  container.replaceChildren(...reports.map((r) => reportCard(r, actions, photoClient)));
}

/** Yükleniyor, boş ve hata durumları için tek mesaj kutusu. */
export function renderState(container, kind, message) {
  const box = element('p', `state state-${kind}`, message);
  if (kind === 'error') box.setAttribute('role', 'alert');
  container.replaceChildren(box);
}

export function renderPagination(container, { page, pageSize, total }, onPage) {
  const pages = totalPages(total, pageSize);
  const prev = element('button', 'button button--ghost', '‹ Önceki');
  const next = element('button', 'button button--ghost', 'Sonraki ›');
  prev.type = 'button';
  next.type = 'button';
  prev.disabled = page <= 1;
  next.disabled = page >= pages;
  prev.addEventListener('click', () => onPage(page - 1));
  next.addEventListener('click', () => onPage(page + 1));
  const info = element('span', 'pagination__info', `${page} / ${pages} · ${total} bildirim`);
  container.replaceChildren(prev, info, next);
}
