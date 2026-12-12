import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Sunucu bu sürede cevap vermezse "ulaşılamadı" sayılır.
const requestTimeout = Duration(seconds: 20);

/// Fotoğraf yükleyen istekler için süre; sunucunun gövde okuma süresinden
/// (30 sn, 408) uzun olmalı ki sunucunun mesajı telefona ulaşsın.
const uploadTimeout = Duration(seconds: 45);

/// Fotoğraflı isteklerin içerik türü.
const _multipartType = 'multipart/form-data';

/// 401 durum kodu: giriş yok ya da oturumun süresi doldu.
const _unauthorized = 401;

/// 401'de oturumu kapatan hata kodu (05-api-design). Yanlış şifrede giriş
/// ucu `INVALID_CREDENTIALS` döner; o oturumu kapatmaz.
const _unauthorizedCode = 'UNAUTHORIZED';

/// Giriş ve yenileme uçları; buradaki 401 oturumu kapatmaz ve yenileme
/// denemez (döngüye girmesin).
const _authPathPrefix = '/api/auth/';

/// Başarılı durum kodları: 200 (dahil) ile 300 (hariç) arası.
const _successStart = 200;
const _successEnd = 300;

/// Hata gövdesi okunamazsa kullanılan kod.
const unknownErrorCode = 'UNKNOWN';

/// Sunucu isteğinin sonucu (05-api-design).
sealed class ApiResponse {
  const ApiResponse();
}

/// 2xx; [body] çözülmüş JSON (gövde yoksa `null`).
final class ApiSuccess extends ApiResponse {
  const ApiSuccess(this.body);

  final Object? body;
}

/// Sunucu hata döndü: `{ "error": { "code", "message", "details" } }`.
final class ApiError extends ApiResponse {
  const ApiError({
    required this.status,
    required this.code,
    required this.message,
  });

  final int status;
  final String code;
  final String message;
}

/// Bağlantı yok, zaman aşımı ya da gövde JSON değil.
final class ApiUnreachable extends ApiResponse {
  const ApiUnreachable();
}

/// Sunucuyla konuşan ortak istemci: adres, `Authorization: Bearer` başlığı,
/// JSON ve hata gövdesi burada; kaynaklar (`*Source`) yalnızca yolu ve
/// çevrilecek modeli bilir. Ağ hataları sonuç tipine çevrilir, istisna
/// dışarı çıkmaz.
class ApiClient {
  ApiClient({
    required this._baseUrl,
    required this._token,
    http.Client? client,
    this._onUnauthorized,
    this._refresh,
  }) : _client = client ?? http.Client();

  final Uri _baseUrl;
  final String? Function() _token;
  final http.Client _client;

  /// 401 gelince, yenileme de olmazsa çağrılır (ör. oturumu kapatıp giriş
  /// ekranına dönmek).
  final void Function()? _onUnauthorized;

  /// 401'de bir kez çağrılır; erişim belirtecini yenilediyse `true` döner ve
  /// istek yeni belirteçle bir kez daha gönderilir.
  final Future<bool> Function()? _refresh;

  /// Ağ dışı isteklerin (ör. `Image.network` ile fotoğraf) başlıkları.
  Map<String, String> get authHeaders => {
    if (_token() case final token?) 'Authorization': 'Bearer $token',
  };

  Future<ApiResponse> get(String path, {Map<String, String>? query}) =>
      _send(http.Request('GET', _url(path, query)));

  Future<ApiResponse> postJson(String path, Map<String, Object?> body) =>
      _send(_jsonRequest('POST', path, body));

  Future<ApiResponse> put(String path, {Map<String, Object?>? body}) => _send(
    body == null
        ? http.Request('PUT', _url(path, null))
        : _jsonRequest('PUT', path, body),
  );

  /// Hazır bir isteği gönderir (ör. fotoğraflı `multipart` istek).
  Future<ApiResponse> send(http.Request request) => _send(request);

  /// [path] yolunun tam adresi.
  Uri url(String path) => _url(path, null);

  Uri _url(String path, Map<String, String>? query) => _baseUrl.replace(
    path: path,
    queryParameters: query == null || query.isEmpty ? null : query,
  );

  http.Request _jsonRequest(
    String method,
    String path,
    Map<String, Object?> body,
  ) => http.Request(method, _url(path, null))
    ..headers['Content-Type'] = 'application/json; charset=utf-8'
    ..body = jsonEncode(body);

  /// İsteği gönderir; oturum düşmüşse bir kez yenileyip tekrar dener, yine
  /// olmazsa [_onUnauthorized] çağrılır.
  Future<ApiResponse> _send(http.Request request) async {
    final response = await _sendOnce(request);
    if (!_endsSession(response, request.url.path)) return response;
    final refresh = _refresh;
    if (refresh != null && await refresh()) {
      final retried = await _sendOnce(_copy(request));
      if (!_endsSession(retried, request.url.path)) return retried;
    }
    _onUnauthorized?.call();
    return response;
  }

  /// Gönderilen istek ikinci kez gönderilemez; aynısı, belirteç yeniden eklenecek.
  http.Request _copy(http.Request request) =>
      http.Request(request.method, request.url)
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes;

  Future<ApiResponse> _sendOnce(http.BaseRequest request) async {
    final token = _token();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    try {
      final timeout = _isUpload(request) ? uploadTimeout : requestTimeout;
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed);
      return _read(response);
    } on http.ClientException {
      return const ApiUnreachable();
    } on TimeoutException {
      return const ApiUnreachable();
    } on FormatException {
      return const ApiUnreachable();
    } on IOException {
      // TLS el sıkışması (HandshakeException) ya da gövde okunurken kopan
      // bağlantı (SocketException): http paketi bunları çevirmeden geçirir.
      return const ApiUnreachable();
    }
  }

  /// Fotoğraflı (`multipart/form-data`) istek mi; [multipartRequest] sıradan
  /// bir `http.Request` kurduğundan türüne değil başlığına bakılır.
  bool _isUpload(http.BaseRequest request) =>
      request.headers['Content-Type']?.startsWith(_multipartType) ?? false;

  ApiResponse _read(http.Response response) {
    final status = response.statusCode;
    final text = utf8.decode(response.bodyBytes);
    if (status >= _successStart && status < _successEnd) {
      return ApiSuccess(text.isEmpty ? null : jsonDecode(text));
    }
    return _error(status, text);
  }

  /// Oturum yalnızca giriş gerektiren bir uç `UNAUTHORIZED` dönünce biter;
  /// giriş ve yenileme uçlarının 401'i (ör. yanlış şifre) bitirmez.
  bool _endsSession(ApiResponse response, String path) =>
      response is ApiError &&
      response.status == _unauthorized &&
      response.code == _unauthorizedCode &&
      !path.startsWith(_authPathPrefix);
}

/// Hata gövdesini okur; biçim beklenenden farklıysa bilinmeyen hata.
ApiError _error(int status, String text) {
  try {
    if (jsonDecode(text) case {
      'error': {'code': final String code, 'message': final String message},
    }) {
      return ApiError(status: status, code: code, message: message);
    }
  } on FormatException {
    // Gövde JSON değil (ör. ara sunucunun HTML sayfası).
  }
  return ApiError(
    status: status,
    code: unknownErrorCode,
    message: 'Sunucu hatası ($status)',
  );
}
