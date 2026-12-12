// Web istemcisinin ayarları. Sır içermez; farklı sunucu için yalnızca adresi değiştir.

/**
 * Dart çekirdeğinin (Shelf) adresi. Canlıda Caddy web'i ve API'yi HTTPS ile aynı
 * adresten sunar, bu yüzden adres boştur (aynı köken). Yerel geliştirmede web düz HTTP
 * ile bir porttan açılır (8000, Live Server 5500 gibi); sunucu aynı bilgisayarda
 * 8080'dedir.
 */
export function apiBaseUrlFor({ protocol, hostname, port } = {}) {
  return protocol === 'http:' && port ? `http://${hostname}:8080` : '';
}

export const API_BASE_URL = apiBaseUrlFor(globalThis.location);

/** 05-api-design: varsayılan sayfa boyutu 20, en fazla 100. */
export const DEFAULT_PAGE_SIZE = 20;
export const MAX_PAGE_SIZE = 100;

/** Çözüm fotoğrafı: sunucudaki sınırla aynı (LocalFileStorage, 5 MB; JPEG ya da PNG). */
export const MAX_PHOTO_MB = 5;
export const MAX_PHOTO_BYTES = MAX_PHOTO_MB * 1024 * 1024;
export const PHOTO_TYPES = ['image/jpeg', 'image/png'];

/** Çözüm notu: domain sınırı (Report.resolve, 500 karakter). */
export const MAX_NOTE_CHARS = 500;

export const LOGIN_PAGE = 'index.html';
export const REPORTS_PAGE = 'reports.html';
