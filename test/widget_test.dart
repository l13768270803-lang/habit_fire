/// 壳门闩的冒烟测试：未登录时应落到登录页。
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_fire/app.dart';
import 'package:habit_fire/features/auth/presentation/auth_providers.dart';

void main() {
  testWidgets('shows login form when signed out', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWithValue(const AsyncData<User?>(null)),
        ],
        child: const HabitFireApp(),
      ),
    );

    expect(find.text('Sign in to track your habits'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('empty credentials show a visible error', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWithValue(const AsyncData<User?>(null)),
        ],
        child: const HabitFireApp(),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter email and password.'), findsOneWidget);
  });
}
