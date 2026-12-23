/// 把 Firebase Auth 错误码映射成登录页可见的英文文案。
library;

import 'package:firebase_auth/firebase_auth.dart';

/// 将任意认证异常转成用户能看懂的短句。
String mapAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled.';
      default:
        return error.message?.trim().isNotEmpty == true
            ? error.message!
            : 'Authentication failed. Try again.';
    }
  }

  return 'Something went wrong. Try again.';
}
