import 'package:apk_idk/data/habit_repository.dart';
import 'package:apk_idk/data/savings_database.dart';
import 'package:apk_idk/features/habits/habit_widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new habit icon keys are persisted and resolved without changing old icons', () async {
    expect(habitIconOptions.length, greaterThanOrEqualTo(30));
    expect(habitIconLabels.keys.toSet(), habitIconOptions.keys.toSet());
    expect(habitIcon('savings'), Icons.savings_outlined);
    final database = SavingsDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = HabitRepository(database);
    final id = await repository.save(name: 'Air', startDate: DateTime(2026, 1, 1), icon: 'water');
    final saved = await repository.get(id);
    expect(saved!.icon, 'water');
    expect(habitIcon(saved.icon), Icons.water_drop_outlined);
  });
}
