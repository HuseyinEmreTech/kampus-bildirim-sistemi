"""Yalnızca sahte seed yüklenmiş yerel/CI sunucusunda çalıştırılır.

Gerçek HTTP taşıması: framework varsayılan başlıkları, CORS ve kalıcı çıkış.
Belirteçler ve kimlik doğrulama yanıtları günlüğe yazılmaz.
"""
import json
import os
import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

BASE_URL = os.environ.get('SECURITY_TEST_BASE_URL', 'http://127.0.0.1:8080')
ALLOWED_ORIGIN = 'http://localhost:8000'
UNKNOWN_ORIGIN = 'https://unknown.test'
STARTUP_ATTEMPTS = 60
STARTUP_INTERVAL = 0.5
REQUEST_TIMEOUT = 3


def request(path, method='GET', body=None, origin=None):
    headers = {}
    if origin:
        headers['Origin'] = origin
    if body is not None:
        headers['Content-Type'] = 'application/json'
    req = Request(BASE_URL + path, method=method, headers=headers,
                  data=None if body is None else json.dumps(body).encode())
    try:
        response = urlopen(req, timeout=REQUEST_TIMEOUT)
    except HTTPError as error:
        response = error
    with response:
        return response.status, response.headers, response.read()


def main():
    for _ in range(STARTUP_ATTEMPTS):
        try:
            if request('/health')[0] == 200:
                break
        except (URLError, TimeoutError):
            time.sleep(STARTUP_INTERVAL)
    else:
        raise RuntimeError('Test sunucusu hazır olmadı.')

    for method in ['GET', 'OPTIONS']:
        status, headers, _ = request('/health', method, origin=ALLOWED_ORIGIN)
        assert status == (200 if method == 'GET' else 204)
        assert headers.get('Access-Control-Allow-Origin') == ALLOWED_ORIGIN
        assert headers.get('X-Powered-By') is None
        assert headers.get('X-XSS-Protection') == '0'
        assert headers.get('X-Frame-Options') == 'DENY'
        assert 'origin' in headers.get('Vary', '').lower()
        _, headers, _ = request('/health', method, origin=UNKNOWN_ORIGIN)
        assert headers.get('Access-Control-Allow-Origin') is None

    status, _, raw = request('/api/auth/login', 'POST', {
        'email': 'ayse@ornek.edu', 'password': 'Demo.1234',
    })
    assert status == 200
    refresh = json.loads(raw)['refreshToken']
    assert request('/api/auth/logout', 'POST', {'refreshToken': refresh})[0] == 204
    assert request('/api/auth/logout', 'POST', {'refreshToken': refresh})[0] == 204
    assert request('/api/auth/refresh', 'POST', {'refreshToken': refresh})[0] == 401
    assert request('/api/auth/logout', 'POST', {})[0] == 400
    assert request('/api/auth/logout', 'POST', {'refreshToken': 123})[0] == 400
    print('HTTP güvenlik: başlıklar, CORS, çıkış ve yenileme kontrolleri geçti.')


if __name__ == '__main__':
    main()
