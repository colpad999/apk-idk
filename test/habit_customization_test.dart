import 'package:apk_idk/data/habit_repository.dart';
import 'package:apk_idk/data/savings_database.dart';
import 'package:apk_idk/features/habits/habit_widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('habits keep separate icon, color and schedule settings', () async {
    final db = SavingsDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = HabitRepository(db);
    final first = await repo.save(name: 'Minum', icon: 'water', color: habitColorOptions[5], startDate: DateTime(2026), frequency: HabitFrequency.weeklyDays, scheduledDays: {1, 3});
    final second = await repo.save(name: 'Baca', icon: 'book', color: habitColorOptions[6], startDate: DateTime(2026));
    final a = (await repo.get(first))!;
    final b = (await repo.get(second))!;
    expect(a.icon, 'water');
    expect(b.icon, 'book');
    expect(a.color, habitColorOptions[5]);
    expect(b.color, habitColorOptions[6]);
    expect(a.scheduledDays, {1, 3});
    expect(habitIcon(a.icon), Icons.water_drop_outlined);
    expect(habitIcon(b.icon), Icons.menu_book_outlined);
  });
  test('all selectable habit colors contrast with dark icons', () {
    for (final color in habitColorOptions) {
      final light = Color(color).computeLuminance();
      final dark = const Color(0xFF171717).computeLuminance();
      expect((light + .05) / (dark + .05), greaterThanOrEqualTo(4.5));
    }
  });
}
