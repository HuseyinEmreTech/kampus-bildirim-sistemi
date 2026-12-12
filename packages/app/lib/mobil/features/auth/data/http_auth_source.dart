import '../../../shared/api/api_client.dart';
import 'auth_source.dart';
import 'session.dart';

/// Yanlış e-posta ya da şifrede giriş ucunun durum kodu.
const _rejected = 401;

/// Giriş: `POST /api/auth/login` (05-api-design). 401 bilgiler yanlış;
/// 429 (dakikada 5 deneme), sunucu hatası ve bağlantı sorunu "olmadı".
class HttpAuthSource implements AuthSource {
  HttpAuthSource(this._api);

  final ApiClient _api;

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.postJson('/api/auth/login', {
      'email': email,
      'password': password,
    });
    return switch (response) {
      ApiSuccess(body: final Map<String, Object?> body) =>
        switch (Session.fromJson(body)) {
          final session? => LoginSucceeded(session),
          null => const LoginFailed(),
        },
      ApiSuccess() => const LoginFailed(),
      ApiError(status: _rejected) => const LoginRejected(),
      ApiError() || ApiUnreachable() => const LoginFailed(),
    };
  }
}
