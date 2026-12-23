/// 应用壳：MaterialApp + 按登录状态切换根页面。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/presentation/auth_providers.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/habits/presentation/home_page.dart';
import 'shared/widgets/app_error.dart';
import 'shared/widgets/app_loading.dart';

/// 根组件。未登录进登录页，已登录进 Home。
class HabitFireApp extends ConsumerWidget {
  const HabitFireApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Habit Fire',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE65100)),
        useMaterial3: true,
      ),
      home: authState.when(
        loading: () => const Scaffold(body: AppLoading()),
        error: (error, _) => Scaffold(
          body: AppError(message: 'Could not check sign-in status.\n$error'),
        ),
        data: (user) => user == null ? const LoginPage() : const HomePage(),
      ),
    );
  }
}
