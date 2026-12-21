// Bildirim detayı (#178): açıklama, durum, durum geçmişi ve çözüm notu. Metinler yalnız textContent ile yazılır.
import { showPhoto } from './photo.js';
import { STATUS_LABELS, badgeRow, categoryTile, formatDate, progressBar, renderState } from './reports.js';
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
  return element('li', `history--${status}`, parts.join(' · '));
}

/** Adres varsa kutuya fotoğrafı koyar; indirme `showPhoto`'nun işi (#332). */
function photoBox(path, alt) {
  const box = element('div', 'photo-box');
  if (!path) return box;
  const img = element('img');
  img.alt = alt;
  box.append(img);
  void showPhoto(img, path, api);
  return box;
}

/** Fotoğraf kutusunu etiketiyle birlikte `figure` içine koyar. */
function figure(box, label) {
  const fig = element('figure', 'detail-photo');
  fig.append(box, element('figcaption', '', label));
  return fig;
}

function renderReport(report) {
  const card = element('article', `report-card report-detail report-card--${report.status}`);
  card.dataset.category = report.category;
  const place = report.place || report.buildingName || 'Konum belirtilmemiş';
  const photo = photoBox(report.photoUrl, 'Bildirim fotoğrafı');
  photo.dataset.photo = report.photoUrl ?? '';
  const solvedPhotoUrl = report.status === 'Cozuldu' ? report.resolutionPhotoUrl : null;
  const resolutionPhoto = photoBox(solvedPhotoUrl, 'Sonuç fotoğrafı');
  resolutionPhoto.dataset.resolutionPhoto = report.resolutionPhotoUrl ?? '';

  card.append(
    categoryTile(),
    badgeRow(report),
    element('p', 'report-card__text', report.description),
    element('p', 'report-card__meta', `${place} · ${formatDate(report.createdAt)}`),
    progressBar(report.status),
  );
  if (report.resolutionNote) card.append(element('p', 'resolution-note', `Çözüm notu: ${report.resolutionNote}`));
  const photos = element('div', 'detail-photos');
  if (report.photoUrl) photos.append(figure(photo, 'Bildirim'));
  if (solvedPhotoUrl) photos.append(figure(resolutionPhoto, 'Çözüm'));
  if (photos.children.length > 0) card.append(photos);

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
