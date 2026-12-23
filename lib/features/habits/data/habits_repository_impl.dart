/// HabitsRepository 的 Firestore 实现：users/{uid}/habits/{id}。
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/habit.dart';
import '../domain/habits_failure.dart';
import '../domain/habits_repository.dart';
import 'habit_mapper.dart';

/// 只读写当前 uid 路径下的习惯集合。
class HabitsRepositoryImpl implements HabitsRepository {
  HabitsRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _habits(String uid) {
    return _firestore.collection('users').doc(uid).collection('habits');
  }

  @override
  Stream<List<Habit>> watchAll(String uid) {
    return _habits(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => habitFromDoc(doc.id, doc.data()))
              .toList();
        })
        .handleError((Object error) {
          throw HabitsFailure(_messageFor(error));
        });
  }

  @override
  Future<void> add({required String uid, required String title}) {
    return _guard(() => _habits(uid).add(habitToCreateMap(title)));
  }

  @override
  Future<void> setDone({
    required String uid,
    required String id,
    required bool done,
  }) {
    return _guard(
      () => _habits(uid).doc(id).update(<String, dynamic>{'done': done}),
    );
  }

  @override
  Future<void> delete({required String uid, required String id}) {
    return _guard(() => _habits(uid).doc(id).delete());
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw HabitsFailure(_messageFor(error));
    }
  }

  String _messageFor(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to change these habits.';
        case 'unavailable':
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        default:
          return error.message?.trim().isNotEmpty == true
              ? error.message!
              : 'Could not update habits. Try again.';
      }
    }
    return 'Could not update habits. Try again.';
  }
}
