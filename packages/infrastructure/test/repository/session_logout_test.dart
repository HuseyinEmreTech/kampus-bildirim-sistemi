@Tags(['db'])
library;

import 'dart:io';

import 'package:campus_infrastructure/campus_infrastructure.dart';
import 'package:test/test.dart';

const _userId = 'a2320000-0000-4000-8000-000000000001';

void main() {
  final url = Platform.environment['DATABASE_URL'];
  test('revoke_onlyMatchingSession_idempotent', () async {
    final db = Database.fromUrl(url!);
    final repository = SessionRepositoryImpl(db);
    try {
      await db.execute(
        r'''INSERT INTO users
        (user_id, full_name, email, password_hash, role)
        VALUES ($1, 'Logout test', 'logout232@ornek.edu', 'fake-hash', 'Student')''',
        [_userId],
      );
      final expiry = DateTime.now().toUtc().add(const Duration(days: 1));
      await repository.create(_userId, 'logout232-a', expiry);
      await repository.create(_userId, 'logout232-b', expiry);
      await repository.revoke('logout232-a');
      await repository.revoke('logout232-a');
      await repository.revoke('logout232-unknown');
      final rows = await db.execute(
        r'''SELECT refresh_token_hash, revoked_at IS NULL
        FROM sessions WHERE user_id = $1 ORDER BY refresh_token_hash''',
        [_userId],
      );
      expect(rows, [
        ['logout232-a', false],
        ['logout232-b', true],
      ]);
      expect(
        await repository.rotate('logout232-a', 'logout232-c', expiry),
        isNull,
      );
    } finally {
      await db.execute(r'DELETE FROM sessions WHERE user_id = $1', [_userId]);
      await db.execute(r'DELETE FROM users WHERE user_id = $1', [_userId]);
      await db.close();
    }
  }, skip: url == null ? 'DATABASE_URL tanımlı değil' : false);
}
