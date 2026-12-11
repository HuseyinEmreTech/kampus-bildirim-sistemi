import 'package:flutter/foundation.dart';

import '../../../shared/api/api_client.dart';

import '../data/session.dart';
import '../data/session_store.dart';

/// Uygulamanın oturum durumu; ekranlar `ListenableBuilder` ile dinler.
///
/// Token'ın geçerliliğine sunucu karar verir: kayıtlı oturum varsa girişli
/// sayılır, ilk istekte 401 gelirse [signOut] çağrılır.
class AuthController extends ChangeNotifier {
  /// [api] yoksa (demo modu) çıkışta sunucu çağrılmaz; yalnız yerel oturum silinir.
  AuthController(this._store, {this._api});

  final SessionStore _store;
  final ApiClient? _api;
  Session? _session;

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
