// Web istemcisinin ayarları. Sır içermez; farklı sunucu için yalnızca adresi değiştir.

/** Dart çekirdeğinin (Shelf) adresi. */
export const API_BASE_URL = 'http://localhost:8080';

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
