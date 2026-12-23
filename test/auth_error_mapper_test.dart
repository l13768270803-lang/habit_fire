/// 认证错误映射：错密码和断网必须变成可见英文文案。
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_fire/features/auth/presentation/auth_error_mapper.dart';

void main() {
  test('maps wrong password', () {
    final message = mapAuthError(
      FirebaseAuthException(code: 'wrong-password'),
    );
    expect(message, 'Wrong email or password.');
  });

  test('maps network failure', () {
    final message = mapAuthError(
      FirebaseAuthException(code: 'network-request-failed'),
    );
    expect(message, 'Network error. Check your connection.');
  });
}
