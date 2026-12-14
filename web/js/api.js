// Dart çekirdeğinin REST API'si için istemci (05-api-design).
// Proje kuralına uygun olarak hata fırlatmaz; her çağrı { ok, data } ya da { ok: false, error } döner.

const NETWORK_ERROR = { status: 0, code: 'NETWORK_ERROR', message: 'Sunucuya ulaşılamadı.' };
const UNAUTHORIZED = { status: 401, code: 'UNAUTHORIZED', message: 'Oturumun sona erdi, yeniden giriş yap.' };

/**
 * Gönderim sonucunu { ok, data } ya da { ok: false, error } biçimine çevirir.
 * Başarılı yanıtın gövdesi `read` ile okunur; hata gövdesi her zaman JSON'dur.
 */
async function toResult({ response, networkError }, read = (ok) => ok.json()) {
  if (networkError) return { ok: false, error: NETWORK_ERROR };
  if (response.ok) return { ok: true, data: await read(response).catch(() => null) };
  const json = await response.json().catch(() => null);
  const error = json?.error ?? {};
  return {
    ok: false,
    error: {
      status: response.status,
      code: error.code ?? 'UNKNOWN',
      message: error.message || `Beklenmeyen hata (${response.status}).`,
    },
  };
}

export function createApiClient({ baseUrl, store, fetchFn = window.fetch.bind(window), onUnauthorized }) {
  async function send(path, { method = 'GET', body, auth = true } = {}) {
    // FormData'nın Content-Type'ını (sınırıyla birlikte) tarayıcı yazar; elle verilmez.
    const isForm = body instanceof FormData;
    const headers = {};
    if (body !== undefined && !isForm) headers['Content-Type'] = 'application/json';
    if (auth) headers.Authorization = `Bearer ${store.accessToken()}`;
    try {
      const response = await fetchFn(`${baseUrl}${path}`, {
        method,
        headers,
        body: body === undefined || isForm ? body : JSON.stringify(body),
      });
      return { response };
    } catch {
      return { networkError: true };
    }
  }

  async function refreshSession() {
    const refreshToken = store.refreshToken();
    if (!refreshToken) return false;
    const result = await toResult(
      await send('/api/auth/refresh', { method: 'POST', body: { refreshToken }, auth: false }),
    );
    if (!result.ok) return false;
    store.save(result.data);
    return true;
  }

  function endSession() {
    store.clear();
    onUnauthorized?.();
    return { ok: false, error: UNAUTHORIZED };
  }

  /** Korumalı istek: 401 gelirse bir kez yeniler, olmazsa oturumu kapatıp girişe yönlendirir. */
  async function authorized(path, options = {}) {
    if (!store.hasSession()) return endSession();
    let sent = await send(path, options);
    if (sent.response?.status === 401) {
      if (!(await refreshSession())) return endSession();
      sent = await send(path, options);
      if (sent.response?.status === 401) return endSession();
    }
    return toResult(sent, options.read);
  }

  return {
    async login(email, password) {
      const result = await toResult(
        await send('/api/auth/login', { method: 'POST', body: { email, password }, auth: false }),
      );
      if (result.ok) store.save(result.data);
      return result;
    },
    async logout() {
      const refreshToken = store.refreshToken();
      store.clear();
      if (!refreshToken) return { ok: true, data: null };
      return toResult(await send('/api/auth/logout', {
        method: 'POST', body: { refreshToken }, auth: false,
      }));
    },
    /** Dosyayı (ör. fotoğraf) Bearer belirteciyle indirir; `data` bir Blob'dur. */
    getBlob(path) {
      return authorized(path, { read: (response) => response.blob() });
    },
    listReports(filters) {
      return authorized(`/api/reports?${reportQuery(filters)}`);
    },
    getReport(reportId) {
      return authorized(`/api/reports/${encodeURIComponent(reportId)}`);
    },
    listBuildings() {
      return authorized('/api/buildings');
    },
    /** USR 05: görevli bildirimi üstlenir; başkası önce üstlendiyse 409 (Rule 02). */
    assignReport(reportId) {
      return authorized(`/api/reports/${encodeURIComponent(reportId)}/assignment`, { method: 'PUT' });
    },
    /** USR 06: sonuç fotoğrafı (zorunlu, Rule 04) ve isteğe bağlı notla çözer. */
    resolveReport(reportId, photo, note) {
      const form = new FormData();
      form.append('resolutionPhoto', photo);
      if (note) form.append('note', note);
      return authorized(`/api/reports/${encodeURIComponent(reportId)}/resolution`, { method: 'PUT', body: form });
    },
  };
}

/** Boş filtreleri atlayarak sorgu dizgesi üretir. */
export function reportQuery({ status, category, buildingId, page, pageSize }) {
  const params = new URLSearchParams();
  if (status) params.set('status', status);
  if (category) params.set('category', category);
  if (buildingId) params.set('buildingId', buildingId);
  params.set('page', String(page));
  params.set('pageSize', String(pageSize));
  return params.toString();
}
