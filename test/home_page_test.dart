/// Home 列表冒烟：空态和已有习惯都能显示。
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_fire/features/auth/presentation/auth_providers.dart';
import 'package:habit_fire/features/habits/domain/habit.dart';
import 'package:habit_fire/features/habits/presentation/habits_providers.dart';
import 'package:habit_fire/features/habits/presentation/home_page.dart';

void main() {
  testWidgets('shows empty state when there are no habits', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWithValue(const AsyncData<User?>(null)),
          habitsProvider.overrideWithValue(const AsyncData(<Habit>[])),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );

    expect(find.text('No habits yet. Add one to get started.'), findsOneWidget);
  });

  testWidgets('shows habit titles from the stream', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWithValue(const AsyncData<User?>(null)),
          habitsProvider.overrideWithValue(
            AsyncData(<Habit>[
              Habit(
                id: '1',
                title: 'Walk',
                done: false,
                createdAt: DateTime.utc(2026, 1, 1),
              ),
            ]),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );

    expect(find.text('Walk'), findsOneWidget);
  });
}
