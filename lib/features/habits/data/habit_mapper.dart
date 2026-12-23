/// Habit 与 Firestore 文档之间的手写映射。
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/habit.dart';

/// 把文档转成领域实体。
Habit habitFromDoc(String id, Map<String, dynamic> data) {
  return Habit(
    id: id,
    title: (data['title'] as String?)?.trim() ?? '',
    done: data['done'] as bool? ?? false,
    createdAt: _readCreatedAt(data['createdAt']),
  );
}

/// 新建文档时写入的字段；id 由 Firestore 生成。
Map<String, dynamic> habitToCreateMap(String title) {
  return <String, dynamic>{
    'title': title,
    'done': false,
    'createdAt': FieldValue.serverTimestamp(),
  };
}

DateTime _readCreatedAt(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}
