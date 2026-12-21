// Bildirim fotoğrafları. Sunucu /files/... için Bearer belirteci ister; <img src> başlık
// gönderemediğinden fotoğraf istemciyle indirilip geçici bir blob adresiyle gösterilir.

const LOAD_ERROR_TEXT = 'Fotoğraf yüklenemedi';

/** `path`'teki fotoğrafı `img` içinde gösterir; alınamazsa resmin yerine hata metni yazar. */
export async function showPhoto(img, path, client) {
  const result = await client.getBlob(path);
  if (!result.ok || !result.data) {
    showError(img);
    return;
  }
  const url = URL.createObjectURL(result.data);
  img.src = url;
  window.addEventListener('pagehide', () => URL.revokeObjectURL(url), { once: true });
}

function showError(img) {
  const message = document.createElement('p');
  message.setAttribute('role', 'alert');
  message.textContent = LOAD_ERROR_TEXT;
  img.replaceWith(message);
}

/**
 * Liste kartı için küçük resim: indirme başarılıysa `img`'e koyar ve `onShown` çağrılır;
 * olmazsa `img` sessizce kaldırılır (kartta kategori simgesi kalır, hata metni çıkmaz).
 */
export async function showThumbnail(img, path, client, onShown) {
  const result = await client.getBlob(path);
  if (!result.ok || !result.data) {
    img.remove();
    return;
  }
  const url = URL.createObjectURL(result.data);
  img.src = url;
  window.addEventListener('pagehide', () => URL.revokeObjectURL(url), { once: true });
  onShown();
}
