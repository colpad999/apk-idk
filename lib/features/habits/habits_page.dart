import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme/neo_theme.dart';
import '../../data/habit.dart';
import '../../domain/habit_statistics.dart';
import '../../shared/neo_components.dart';
import 'habit_actions.dart';
import 'habit_detail_page.dart';
import 'habit_editor_page.dart';
import 'habit_settings_page.dart';
import 'habit_widgets.dart';

class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});
  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage> {
  int _filter = 0;

  Future<void> _openEditor([Habit? habit, String? example]) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => HabitEditorPage(habit: habit, initialName: example)));
    if (mounted) ref.invalidate(habitsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final palette = NeoPalette.of(context);
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('HABIT TRACKER'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan notifikasi habit',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const HabitSettingsPage())),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'Tambah habit',
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(habitsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            Text('Build Better\nHabits.',
                style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 7),
            Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(today),
                style: TextStyle(color: palette.muted)),
            const SizedBox(height: 17),
            habits.when(
              loading: () => const NeoLoadingState(message: 'Memuat habit…'),
              error: (_, __) => NeoErrorCard(
                  message: 'Habit gagal dimuat. Data lama tetap aman.',
                  onRetry: () => ref.invalidate(habitsProvider)),
              data: (items) {
                if (items.isEmpty) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    NeoEmptyState(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Mulai dari satu kebiasaan.',
                      message: 'Ibadah, kesehatan, belajar, atau kegiatan lainnya—pilih yang sesuai dengan hidupmu.',
                      actionLabel: 'Buat habit pertama',
                      onAction: () => _openEditor(),
                    ),
                    const SizedBox(height: 18),
                    ExpansionTile(
                      title: const Text('Contoh habit untukmu'),
                      childrenPadding: const EdgeInsets.only(bottom: NeoTokens.space12),
                      children: [
                    const SizedBox(height: 9),
                    const Text('Contoh inspirasi—nama bisa diubah sebelum disimpan.', style: TextStyle(fontSize: 12)),
                    for (final group in <String, List<String>>{
                      'IBADAH': ['Sholat Subuh', 'Sholat Dzuhur', 'Sholat Ashar', 'Sholat Maghrib', 'Sholat Isya', 'Membaca Al-Qur’an', 'Berdoa'],
                      'KESEHATAN': ['Minum air putih', 'Makan teratur', 'Olahraga', 'Tidur tepat waktu', 'Menjaga kebersihan diri'],
                      'PENDIDIKAN': ['Mengerjakan tugas sekolah', 'Belajar', 'Membaca buku', 'Mengulang pelajaran', 'Mempelajari hal baru'],
                      'PRODUKTIVITAS': ['Merapikan kamar', 'Membersihkan rumah', 'Membantu keluarga', 'Menyelesaikan pekerjaan', 'Mengatur jadwal'],
                      'PENGEMBANGAN DIRI': ['Membaca', 'Menulis jurnal', 'Belajar keterampilan baru', 'Mengurangi distraksi'],
                      'KEUANGAN': ['Menabung setiap hari', 'Mencatat pengeluaran'],
                    }.entries) ...[
                      const SizedBox(height: 12),
                      Text(group.key, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 5),
                      Wrap(spacing: 7, runSpacing: 7, children: [
                        for (final example in group.value)
                          ActionChip(label: Text(example), onPressed: () => _openEditor(null, example)),
                      ]),
                    ],
                      ],
                    ),
                  ]);
                }
                final active = items.where((habit) => habit.isActive).toList();
                final paused = items.where((habit) => !habit.isActive).toList();
                final stats = active.map((habit) => calculateHabitStatistics(habit)).toList();
                final dailyDone = stats.fold<int>(0, (sum, stat) => sum + stat.daily.completed);
                final dailyTarget = stats.fold<int>(0, (sum, stat) => sum + stat.daily.target);
                final weeklyDone = stats.fold<int>(0, (sum, stat) => sum + stat.weekly.completed);
                final weeklyTarget = stats.fold<int>(0, (sum, stat) => sum + stat.weekly.target);
                final visible = _filter == 0 ? active : _filter == 1 ? paused : items;
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  NeoCard(
                    color: palette.primary,
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('RITME HARI INI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Text('$dailyDone / $dailyTarget', style: Theme.of(context).textTheme.headlineLarge),
                        const SizedBox(height: 5),
                        Text(dailyTarget == 0 ? 'Istirahat juga bagian dari ritme.' : 'Minggu ini: $weeklyDone/$weeklyTarget target tercatat.', style: const TextStyle(fontSize: 12)),
                      ])),
                      const SizedBox(width: 12),
                      NeoProgressRing(progress: dailyTarget == 0 ? 0 : dailyDone / dailyTarget, size: 82),
                    ]),
                  ),
                  const SizedBox(height: 17),
                  Text('MINGGU INI', style: TextStyle(color: palette.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var index = 0; index < 7; index++)
                      Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Column(children: [
                        Text(weekdayLabels[index], style: TextStyle(fontSize: 10, color: palette.muted)),
                        const SizedBox(height: 5),
                        Container(height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: today.weekday == index + 1 ? palette.secondary : palette.surface),
                          child: Center(child: Text('${DateTime(today.year, today.month, today.day - today.weekday + index + 1).day}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)))),
                      ]))),
                  ]),
                  const SizedBox(height: 17),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: 0, label: Text('Aktif (${active.length})')),
                      ButtonSegment(value: 1, label: Text('Jeda (${paused.length})')),
                      const ButtonSegment(value: 2, label: Text('Semua')),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (selection) => setState(() => _filter = selection.first),
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(height: 15),
                  if (visible.isEmpty)
                    NeoCard(child: Text(_filter == 1 ? 'Tidak ada habit yang dijeda.' : 'Belum ada habit pada filter ini.')),
                  for (final habit in visible) ...[
                    _HabitCard(habit: habit),
                    const SizedBox(height: 13),
                  ],
                ]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = NeoPalette.of(context);
    final today = DateTime.now();
    final stats = calculateHabitStatistics(habit);
    return NeoCard(
      padding: EdgeInsets.zero,
      color: habit.id.isEven ? palette.surface : null,
      shadow: false,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => HabitDetailPage(habitId: habit.id))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              HabitIconBadge(habit: habit),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(habit.name, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(habit.frequencyLabel, style: TextStyle(color: palette.muted, fontSize: 11)),
                ]),
              ),
              const SizedBox(width: 6),
              NeoTag(habit.isActive ? 'AKTIF' : 'JEDA', color: habit.isActive ? palette.primary : palette.highlight),
            ]),
            if (habit.description.isNotEmpty) ...[
              const SizedBox(height: 9),
              Text(habit.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: palette.muted, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Row(children: [Text('${stats.streak}', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(width: 6), Expanded(child: Text('${stats.streakUnit} konsisten', style: const TextStyle(fontSize: 11)))])),
              Text('Minggu ${stats.weekly.label}', style: TextStyle(color: palette.muted, fontSize: 11)),
            ]),
            const SizedBox(height: 7),
            NeoProgressBar(progress: stats.weekly.ratio, color: Color(habit.color)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: Text(habit.hasReminder ? '🔔 ${habit.reminders.where((r) => r.enabled).length} pengingat' : 'Tanpa pengingat',
                    style: TextStyle(color: palette.muted, fontSize: 11)),
              ),
              HabitCompletionButton(
                habit: habit,
                date: today,
                onPressed: () => toggleHabitCompletion(context, ref, habit, today),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
