import 'package:flutter/foundation.dart';

import '../../../shared/api/api_client.dart';

import '../data/session.dart';
import '../data/session_store.dart';

/// Uygulamanın oturum durumu; ekranlar `ListenableBuilder` ile dinler.
///
/// Token'ın geçerliliğine sunucu karar verir: kayıtlı oturum varsa girişli
/// sayılır; istekte 401 gelirse önce [refresh], o da olmazsa [signOut].
class AuthController extends ChangeNotifier {
  /// [api] yoksa (demo modu) çıkışta sunucu çağrılmaz; yalnız yerel oturum silinir.
  AuthController(this._store, {this._api});

  final SessionStore _store;
  final ApiClient? _api;
  Session? _session;

  /// Süren yenileme; aynı anda gelen 401'ler tek istek gönderir, çünkü
  /// yenileme belirteci tek kullanımlık (05-api-design).
  Future<bool>? _refreshing;

  Session? get session => _session;
  bool get isLoggedIn => _session != null;

  /// Uygulama açılırken kayıtlı oturumu okur (otomatik giriş).
  Future<void> restore() async {
    _session = await _store.read();
    notifyListeners();
  }

  Future<void> signIn(Session session) async {
    await _store.write(session);
    _session = session;
    notifyListeners();
  }

  /// Yenileme belirteciyle yeni belirteç çifti alıp saklar (`POST
  /// /api/auth/refresh`); alamazsa `false`. Ekran değişmediği için dinleyenlere
  /// haber verilmez.
  Future<bool> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final refreshToken = _session?.refreshToken;
    final api = _api;
    if (refreshToken == null || api == null) return false;
    final response = await api.postJson('/api/auth/refresh', {
      'refreshToken': refreshToken,
    });
    if (response case ApiSuccess(body: final Map<String, Object?> body)) {
      final session = Session.fromJson(body);
      if (session == null) return false;
      await _store.write(session);
      _session = session;
      return true;
    }
    return false;
  }

  Future<void> signOut() async {
    final refreshToken = _session?.refreshToken;
    await _store.clear();
    _session = null;
    notifyListeners();
    final api = _api;
    if (refreshToken != null && api != null) {
      await api.postJson('/api/auth/logout', {'refreshToken': refreshToken});
    }
  }
}
