import { reportQuery } from './api.js';
import {
  CATEGORY_LABELS,
  STATUS_LABELS,
  assignAndRefresh,
  fillBuildingFilter,
  normalizeBuildings,
  readFilters,
  renderPagination,
  renderReportList,
  renderState,
  resolveAndRefresh,
  showNotice,
} from './reports.js';
import { api, redirectToLogin, store } from './session.js';

const form = document.getElementById('filtreler');
const list = document.getElementById('liste');
const pagination = document.getElementById('sayfalama');
const message = document.getElementById('mesaj');

let filters = readFilters(location.search);

function addOptions(select, entries) {
  for (const [value, label] of entries) select.add(new Option(label, value));
}

function errorMessage(error) {
  if (error.code === 'FORBIDDEN') return 'Bu liste yalnızca görevliler içindir.';
  if (error.code === 'NETWORK_ERROR') return 'Sunucuya ulaşılamadı. Bağlantını kontrol edip sayfayı yenile.';
  return error.message;
}

/** Üstlen/Çöz sonucunu listenin üstündeki mesaj kutusunda gösterir. */
function notify(text, kind) {
  showNotice(message, text, kind);
}

/** Görevli işlemleri; yalnızca görevli oturumunda kartlara eklenir. */
function staffActions() {
  const user = store.user();
  if (user?.role !== 'Staff') return undefined;
  const ui = { notify, refresh: loadReports };
  return {
    userId: user.userId,
    onAssign: (reportId) => assignAndRefresh(api, reportId, ui),
    onResolve: (reportId, form) => resolveAndRefresh(api, reportId, form, ui),
  };
}

async function loadReports() {
  history.replaceState(null, '', `?${reportQuery(filters)}`);
  renderState(list, 'loading', 'Yükleniyor…');
  pagination.replaceChildren();
  const result = await api.listReports(filters);
  if (!result.ok) {
    renderState(list, 'error', errorMessage(result.error));
    return;
  }
  const { items = [], page = filters.page, pageSize = filters.pageSize, total = 0 } = result.data ?? {};
  renderReportList(list, items, staffActions(), api);
  if (total > 0) renderPagination(pagination, { page, pageSize, total }, goToPage);
}

function goToPage(page) {
  filters = { ...filters, page };
  void loadReports();
  window.scrollTo({ top: 0 });
}

/** Bina seçeneklerini doldurur; adresteki bina seçili kalır, liste alınamazsa süzgeç "Tümü"dür. */
async function loadBuildings() {
  const result = await api.listBuildings();
  const buildings = result.ok ? normalizeBuildings(result.data) : [];
  filters = { ...filters, buildingId: fillBuildingFilter(form.buildingId, buildings, filters.buildingId) };
}

function start() {
  if (!store.hasSession()) {
    redirectToLogin();
    return;
  }
  document.getElementById('kullanici').textContent = store.user()?.fullName ?? '';
  document.getElementById('cikis').addEventListener('click', async () => {
    await api.logout();
    redirectToLogin();
  });

  addOptions(form.status, Object.entries(STATUS_LABELS));
  addOptions(form.category, Object.entries(CATEGORY_LABELS));
  form.status.value = filters.status;
  form.category.value = filters.category;
  form.addEventListener('change', () => {
    filters = { ...filters, ...Object.fromEntries(new FormData(form)), page: 1 };
    void loadReports();
  });

  void loadBuildings().then(loadReports);
}

start();
