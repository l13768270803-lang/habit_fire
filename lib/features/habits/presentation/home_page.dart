/// 已登录根页面：习惯列表，以及加 / 勾 / 删 / 登出。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../auth/presentation/auth_error_mapper.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/habit.dart';
import '../domain/habits_failure.dart';
import 'habits_providers.dart';

/// 已登录时的根页面。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).signOut();
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, mapAuthError(error));
    }
  }

  Future<void> _addHabit(BuildContext context, WidgetRef ref) async {
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _AddHabitDialog(),
    );
    if (title == null || title.isEmpty) {
      return;
    }

    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) {
      return;
    }

    try {
      await ref.read(habitsRepositoryProvider).add(uid: uid, title: title);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, _habitsMessage(error));
    }
  }

  Future<void> _setDone(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
    bool done,
  ) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) {
      return;
    }

    try {
      await ref.read(habitsRepositoryProvider).setDone(
            uid: uid,
            id: habit.id,
            done: done,
          );
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, _habitsMessage(error));
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) {
      return;
    }

    try {
      await ref.read(habitsRepositoryProvider).delete(uid: uid, id: habit.id);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, _habitsMessage(error));
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _habitsMessage(Object error) {
    if (error is HabitsFailure) {
      return error.message;
    }
    return 'Could not update habits. Try again.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsState = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Fire'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _signOut(context, ref),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add habit',
        onPressed: () => _addHabit(context, ref),
        child: const Icon(Icons.add),
      ),
      body: habitsState.when(
        loading: () => const AppLoading(),
        error: (error, _) => AppError(
          message: _habitsMessage(error),
          onRetry: () => ref.invalidate(habitsProvider),
        ),
        data: (habits) {
          if (habits.isEmpty) {
            return const Center(
              child: Text('No habits yet. Add one to get started.'),
            );
          }

          return ListView.builder(
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              return CheckboxListTile(
                value: habit.done,
                title: Text(
                  habit.title,
                  style: habit.done
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                secondary: IconButton(
                  tooltip: 'Delete',
                  onPressed: () => _delete(context, ref, habit),
                  icon: const Icon(Icons.delete_outline),
                ),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  _setDone(context, ref, habit, value);
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// 新增习惯的对话框。
class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog();

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add habit'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Title',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
