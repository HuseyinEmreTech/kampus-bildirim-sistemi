import 'package:campus_app/mobil/features/auth/data/session.dart';
import 'package:campus_app/mobil/features/auth/data/session_store.dart';

/// Oturumu yalnızca bellekte tutan depo; uygulama kapanınca oturum düşer.
/// Yalnız testlerde; uygulama şifreli `SecureSessionStore` kullanır.
class MemorySessionStore implements SessionStore {
  Session? _session;

  @override
  Future<Session?> read() async => _session;

  @override
  Future<void> write(Session session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}
