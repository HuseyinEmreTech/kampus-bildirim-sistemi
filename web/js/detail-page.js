// Bildirim detayı (#178): açıklama, durum, durum geçmişi ve çözüm notu. Metinler yalnız textContent ile yazılır.
import { showPhoto } from './photo.js';
import { CATEGORY_LABELS, STATUS_LABELS, formatDate, renderState } from './reports.js';
import { api, redirectToLogin, store } from './session.js';

const detail = document.getElementById('detay');

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function errorMessage(error) {
  if (error.status === 404) return 'Bildirim bulunamadı.';
  if (error.code === 'NETWORK_ERROR') return 'Sunucuya ulaşılamadı. Bağlantını kontrol edip sayfayı yenile.';
  return error.message;
}

function historyRow({ status, changedAt, note }) {
  const parts = [STATUS_LABELS[status] ?? status, formatDate(changedAt)];
  if (note) parts.push(note);
  return element('li', '', parts.join(' · '));
}

/** Adres varsa kutuya fotoğrafı koyar; indirme `showPhoto`'nun işi (#332). */
function photoBox(path, alt) {
  const box = element('div');
  if (!path) return box;
  const img = element('img');
  img.alt = alt;
  box.append(img);
  void showPhoto(img, path, api);
  return box;
}

function renderReport(report) {
  const card = element('article', `report-card report-card--${report.status}`);
  const header = element('header', 'report-card__header');
  header.append(
    element('span', 'badge badge--category', CATEGORY_LABELS[report.category] ?? report.category),
    element('span', `badge badge--status badge--${report.status}`, STATUS_LABELS[report.status] ?? report.status),
  );
  const place = report.place || report.buildingName || 'Konum belirtilmemiş';
  const photo = photoBox(report.photoUrl, 'Bildirim fotoğrafı');
  photo.dataset.photo = report.photoUrl ?? '';
  const solvedPhotoUrl = report.status === 'Cozuldu' ? report.resolutionPhotoUrl : null;
  const resolutionPhoto = photoBox(solvedPhotoUrl, 'Sonuç fotoğrafı');
  resolutionPhoto.dataset.resolutionPhoto = report.resolutionPhotoUrl ?? '';

  card.append(
    header,
    element('p', 'report-card__text', report.description),
    element('p', 'report-card__meta', `${place} · ${formatDate(report.createdAt)}`),
    photo,
  );
  if (report.resolutionNote) card.append(element('p', '', `Çözüm notu: ${report.resolutionNote}`));
  card.append(resolutionPhoto);

  const history = element('ol', 'history');
  history.append(...(report.history ?? []).map(historyRow));
  detail.replaceChildren(card, element('h2', '', 'Durum geçmişi'), history);
}

async function start() {
  if (!store.hasSession()) {
    redirectToLogin();
    return;
  }
  document.getElementById('kullanici').textContent = store.user()?.fullName ?? '';
  document.getElementById('cikis').addEventListener('click', async () => {
    await api.logout();
    redirectToLogin();
  });

  const reportId = new URLSearchParams(location.search).get('id');
  if (!reportId) {
    renderState(detail, 'error', 'Bildirim bulunamadı.');
    return;
  }
  renderState(detail, 'loading', 'Yükleniyor…');
  const result = await api.getReport(reportId);
  if (!result.ok) {
    renderState(detail, 'error', errorMessage(result.error));
    return;
  }
  renderReport(result.data);
}

await start();
