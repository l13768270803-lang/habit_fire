/// 习惯实体：纯 Dart，不含 Flutter / Firebase。
library;

/// 一条习惯记录。
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  final String id;
  final String title;
  final bool done;
  final DateTime createdAt;
}
