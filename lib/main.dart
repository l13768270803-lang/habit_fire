/// 进程唯一入口：初始化 Firebase，挂上 Riverpod，再启动应用壳。
library;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'shared/widgets/app_error.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    runApp(_FirebaseInitErrorApp(message: error.toString()));
    return;
  }

  runApp(const ProviderScope(child: HabitFireApp()));
}

/// Firebase 初始化失败时的兜底界面，避免白屏。
class _FirebaseInitErrorApp extends StatelessWidget {
  const _FirebaseInitErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Fire',
      home: Scaffold(
        body: AppError(
          message: 'Could not start Firebase.\n$message',
        ),
      ),
    );
  }
}
