/// habits providers：绑定仓库实现，并让列表流跟随当前 uid。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/habits_repository_impl.dart';
import '../domain/habit.dart';
import '../domain/habits_repository.dart';

/// 仓库注入点；测试里可 override 成假实现。
final habitsRepositoryProvider = Provider<HabitsRepository>((ref) {
  return HabitsRepositoryImpl();
});

/// 当前登录用户的习惯列表。uid 为空时返回空流，不挂旧用户 snapshot。
final habitsProvider = StreamProvider<List<Habit>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null || uid.isEmpty) {
    return Stream<List<Habit>>.value(const <Habit>[]);
  }
  return ref.watch(habitsRepositoryProvider).watchAll(uid);
});
