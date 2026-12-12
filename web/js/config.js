// Web istemcisinin ayarları. Sır içermez; farklı sunucu için yalnızca adresi değiştir.

/**
 * Dart çekirdeğinin (Shelf) adresi. Canlıda Caddy web'i ve API'yi aynı adresten sunar,
 * bu yüzden adres boştur (aynı köken). Yerel geliştirmede web `localhost:8000`'den
 * açılır ve sunucu 8080'dedir.
 */
export function apiBaseUrlFor({ hostname, port } = {}) {
  return hostname === 'localhost' && port === '8000' ? 'http://localhost:8080' : '';
}

export const API_BASE_URL = apiBaseUrlFor(globalThis.location);

/** 05-api-design: varsayılan sayfa boyutu 20, en fazla 100. */
export const DEFAULT_PAGE_SIZE = 20;
export const MAX_PAGE_SIZE = 100;

export const LOGIN_PAGE = 'index.html';
export const REPORTS_PAGE = 'reports.html';
