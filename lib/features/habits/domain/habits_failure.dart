/// 习惯读写失败：给 UI 的可见英文原因，不含 Firebase 类型。
library;

/// 仓库把底层错误收成这一类，presentation 只展示 message。
class HabitsFailure implements Exception {
  const HabitsFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
