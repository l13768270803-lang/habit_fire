/// 习惯文档映射：缺字段时给安全默认值。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_fire/features/habits/data/habit_mapper.dart';

void main() {
  test('maps title and done from a document', () {
    final habit = habitFromDoc('abc', <String, dynamic>{
      'title': 'Walk',
      'done': true,
      'createdAt': DateTime.utc(2026, 1, 2),
    });

    expect(habit.id, 'abc');
    expect(habit.title, 'Walk');
    expect(habit.done, isTrue);
    expect(habit.createdAt, DateTime.utc(2026, 1, 2));
  });

  test('create map starts unfinished', () {
    final data = habitToCreateMap('Read');
    expect(data['title'], 'Read');
    expect(data['done'], isFalse);
    expect(data.containsKey('createdAt'), isTrue);
  });
}
