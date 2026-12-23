/// FirebaseAuth 薄封装：把 SDK 挡在 data 层，presentation 不直接 new。
library;

import 'package:firebase_auth/firebase_auth.dart';

/// Email/密码注册、登录、登出，以及认证状态流。
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  /// 当前用户变化流；登出时发出 null。
  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  /// 用邮箱和密码登录。
  Future<void> signIn({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// 用邮箱和密码注册新账号。
  Future<void> register({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// 登出当前账号。
  Future<void> signOut() => _firebaseAuth.signOut();
}
