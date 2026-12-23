/// 习惯仓库接口：presentation 只依赖这里，不碰 Firestore。
library;

import 'habit.dart';

/// 当前用户习惯的读写契约。
abstract class HabitsRepository {
  /// 监听该用户的全部习惯。
  Stream<List<Habit>> watchAll(String uid);

  /// 新增一条未完成习惯。
  Future<void> add({required String uid, required String title});

  /// 勾选或取消完成。
  Future<void> setDone({
    required String uid,
    required String id,
    required bool done,
  });

  /// 删除一条习惯。
  Future<void> delete({required String uid, required String id});
}
