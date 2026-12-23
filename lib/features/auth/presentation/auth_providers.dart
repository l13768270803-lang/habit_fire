/// auth 公开 providers：组装 AuthService，并向壳暴露登录状态与写操作。
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_service.dart';

/// FirebaseAuth 薄封装的注入点。
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// 当前登录用户；未登录为 null。app.dart 用它做门闩。
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});
