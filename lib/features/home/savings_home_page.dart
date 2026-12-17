import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme/neo_theme.dart';
import '../../core/utils/currency.dart';
import '../../data/savings_transaction.dart';
import '../../data/habit.dart';
import '../../shared/neo_components.dart';
import '../../shared/neo_feedback.dart';
import '../../shared/transaction_tile.dart';
import '../budget/budget_page.dart';
import '../goals/goals_page.dart';
import '../goals/goal_editor_page.dart';
import '../habits/habit_editor_page.dart';
import '../habits/habit_checkins_page.dart';
import '../habits/habit_actions.dart';
import '../settings/profile_page.dart';
import '../goals/goal_cover.dart';
import '../backup/backup_page.dart';
import '../simulator/savings_simulator_page.dart';
import '../transactions/add_transaction_sheet.dart';
import '../transactions/transactions_page.dart';
import '../habits/habits_page.dart';
import '../statistics/statistics_page.dart';
import '../navigation/navigation_center_page.dart';

class SavingsHomePage extends ConsumerStatefulWidget {
  const SavingsHomePage({super.key});

  @override
  ConsumerState<SavingsHomePage> createState() => _SavingsHomePageState();
}

class _SavingsHomePageState extends ConsumerState<SavingsHomePage> {
  int _selectedIndex = 0;

  Future<void> _addTransaction(
      {TransactionType type = TransactionType.income, int? goalId}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          AddTransactionSheet(initialType: type, initialGoalId: goalId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final destinations = [
      const _Destination('Home', Icons.home_outlined, Icons.home_rounded),
      const _Destination('Habit', Icons.checklist_outlined, Icons.checklist_rounded),
      const _Destination('Savings', Icons.flag_outlined, Icons.flag_rounded),
      const _Destination('More', Icons.grid_view_outlined, Icons.grid_view_rounded),
    ];
    return Scaffold(
      appBar: NeoHeader(
        title: 'COLPAD SAVINGS',
        leading: NeoIconButton(
          tooltip: 'Buka pusat fitur', icon: Icons.menu_rounded,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => NavigationCenterPage(openTab: (index) => setState(() => _selectedIndex = index)))),
        ),
        actions: [
          NeoIconButton(
            tooltip: ref.watch(hideBalanceProvider) ? 'Tampilkan saldo' : 'Sembunyikan saldo',
            icon: ref.watch(hideBalanceProvider) ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            onPressed: () => ref.read(hideBalanceProvider.notifier).state = !ref.read(hideBalanceProvider),
          ),
          NeoIconButton(tooltip: 'Pengingat habit', icon: Icons.notifications_none_rounded,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HabitsPage()))),
          NeoIconButton(tooltip: 'Pengaturan', icon: Icons.tune_rounded,
            onPressed: () => setState(() => _selectedIndex = 4)),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: [
        DashboardPage(
            onAdd: _addTransaction,
            onOpenTab: (index) => setState(() => _selectedIndex = index)),
        GoalsPage(
            onAllocate: (type, goalId) =>
                _addTransaction(type: type, goalId: goalId)),
        const TransactionsPage(),
        const StatisticsPage(),
        _SettingsPage(
            onOpenCenter: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NavigationCenterPage(openTab: (index) => setState(() => _selectedIndex = index)))),
            onOpenBudget: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Scaffold(appBar: AppBar(title: const Text('BUDGET PLANNER')), body: const BudgetPage()))),
            onOpenActivity: () => setState(() => _selectedIndex = 2),
            onOpenBackup: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BackupPage())),
            onOpenHabits: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HabitsPage())),
            onOpenSimulator: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (context) => const SavingsSimulatorPage()))),
        const HabitsPage(),
      ]),
      floatingActionButton: _selectedIndex == 0 || _selectedIndex == 2
          ? FloatingActionButton.extended(
              onPressed: () => _addTransaction(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat'),
              backgroundColor: palette.primary,
              foregroundColor: palette.text,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                  side: BorderSide(color: palette.border, width: 1.5)),
              elevation: 0)
          : null,
      bottomNavigationBar: _NeoNavigationBar(
        destinations: destinations,
        selectedIndex: switch (_selectedIndex) { 0 => 0, 5 => 1, 1 || 2 || 3 => 2, _ => 3 },
        onSelect: (index) => setState(() => _selectedIndex = [0, 5, 1, 4][index]),
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _NeoNavigationBar extends StatelessWidget {
  const _NeoNavigationBar(
      {required this.destinations,
      required this.selectedIndex,
      required this.onSelect});

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return SafeArea(top: false, child: Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 16, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border, width: NeoTokens.border),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: palette.shadow, offset: NeoTokens.shadow)],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        child: Row(children: [
          for (var index = 0; index < destinations.length; index++)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(selected: index == selectedIndex, button: true,
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 1),
                    decoration: BoxDecoration(
                      color: index == selectedIndex ? palette.primary : Colors.transparent,
                      border: Border.all(color: index == selectedIndex ? palette.border : Colors.transparent, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(index == selectedIndex ? destinations[index].selectedIcon : destinations[index].icon, size: 20, color: palette.text),
                      const SizedBox(height: 2),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(destinations[index].label, maxLines: 1,
                        style: TextStyle(color: palette.text, fontSize: 11, fontWeight: FontWeight.w800))),
                    ]),
                  ),
                ),
              ),
            )),
        ]),
      ),
    ));
  }
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage(
      {required this.onAdd, required this.onOpenTab, super.key});

  final Future<void> Function({TransactionType type, int? goalId}) onAdd;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(savingsSummaryProvider);
    final transactions = ref.watch(transactionsProvider);
    final weekly = ref.watch(weeklyActivityProvider);
    final goals = ref.watch(savingGoalsProvider);
    final sources = ref.watch(incomeSourcesProvider);
    final hidden = ref.watch(hideBalanceProvider);
    final palette = NeoPalette.of(context);
    final dateLabel =
        DateFormat('EEEE, d MMMM', 'id_ID').format(DateTime.now());
    final profileName = ref.watch(localProfileProvider).valueOrNull?.name.trim();
    final hour = DateTime.now().hour;
    final greeting = hour < 11 ? 'Selamat pagi' : hour < 15 ? 'Selamat siang' : hour < 18 ? 'Selamat sore' : 'Selamat malam';

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(savingsSummaryProvider);
        ref.invalidate(transactionsProvider);
        ref.invalidate(weeklyActivityProvider);
        ref.invalidate(savingGoalsProvider);
        ref.invalidate(incomeSourcesProvider);
        ref.invalidate(habitsProvider);
        await ref.read(savingsSummaryProvider.future);
      },
      child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(greeting.toUpperCase(), style: TextStyle(color: palette.muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(profileName == null || profileName.isEmpty ? 'Halo, Penabung!' : 'Halo, $profileName!', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(dateLabel, style: TextStyle(color: palette.text, fontWeight: FontWeight.w700)),
              ])),
              NeoIconButton(tooltip: 'Buka profil', icon: Icons.person_outline_rounded, color: palette.primary, onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProfilePage()))),
            ]),
            const SizedBox(height: 20),
            summary.when(
              loading: () => const NeoCard(
                  child: SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()))),
              error: (error, stack) => _InlineError(
                  onRetry: () => ref.invalidate(savingsSummaryProvider)),
              data: (value) => _HeroBalance(summary: value, hidden: hidden),
            ),
            const SizedBox(height: 17),
            summary.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (value) => Row(children: [
                Expanded(child: NeoCard(padding: const EdgeInsets.all(12), child: _HeroMetric(label: 'PEMASUKAN', value: hidden ? '••••' : formatRupiah(value.totalIncome), icon: Icons.south_west_rounded))),
                const SizedBox(width: 12),
                Expanded(child: NeoCard(padding: const EdgeInsets.all(12), child: _HeroMetric(label: 'PENGELUARAN', value: hidden ? '••••' : formatRupiah(value.totalExpense), icon: Icons.north_east_rounded))),
              ]),
            ),
            const SizedBox(height: 24),
            const NeoSectionTitle('HABIT × SAVING'),
            const SizedBox(height: 10),
            _BalancedOverview(
              habits: ref.watch(habitsProvider), summary: summary, goals: goals,
              hidden: hidden, onHabit: () => onOpenTab(5), onSaving: () => onOpenTab(1),
            ),
            const SizedBox(height: 20),
            NeoCard(shadow: false, color: palette.highlight, child: Row(children: [
              Icon(Icons.phone_android_rounded, color: palette.text),
              const SizedBox(width: 10),
              const Expanded(child: Text('Data tersimpan di perangkat. File backup tidak terenkripsi; simpan secara pribadi.', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
            ])),
            const SizedBox(height: 20),
            const NeoSectionTitle('AKSI CEPAT'),
            const SizedBox(height: 9),
            LayoutBuilder(builder: (context, constraints) {
              final columns = constraints.maxWidth < 320 ? 1 : 2;
              final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
              final actions = [
                (Icons.south_west_rounded, 'Pemasukan', () => onAdd(type: TransactionType.income), palette.accent),
                (Icons.north_east_rounded, 'Pengeluaran', () => onAdd(type: TransactionType.expense), palette.highlight),
                (Icons.checklist_rounded, 'Tambah habit', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HabitEditorPage())), palette.primary),
                (Icons.flag_outlined, 'Tambah tujuan', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GoalEditorPage())), palette.secondary),
              ];
              return Wrap(spacing: 10, runSpacing: 10, children: [
                for (final action in actions)
                  SizedBox(width: width, child: NeoActionButton(icon: action.$1, label: action.$2, onPressed: action.$3, color: action.$4)),
              ]);
            }),
            const SizedBox(height: 20),
            NeoSectionTitle('AKTIVITAS KEUANGAN',
                trailing: NeoTag('7 HARI', color: palette.accent)),
            const SizedBox(height: 9),
            weekly.when(
              loading: () => const NeoCard(
                  child: SizedBox(
                      height: 175,
                      child: Center(child: CircularProgressIndicator()))),
              error: (error, stack) => _InlineError(
                  onRetry: () => ref.invalidate(weeklyActivityProvider)),
              data: (value) => _WeeklyCard(activity: value, hidden: hidden),
            ),
            const SizedBox(height: 20),
            NeoSectionTitle('TARGET PRIORITAS',
                trailing: _HomeLink(
                    onPressed: () => onOpenTab(1), label: 'Semua')),
            const SizedBox(height: 8),
            goals.when(
              loading: () => const NeoCard(child: LinearProgressIndicator()),
              error: (error, stack) => _InlineError(
                  onRetry: () => ref.invalidate(savingGoalsProvider)),
              data: (items) => items.isEmpty
                  ? NeoCard(
                      color: palette.accent,
                      child: Row(children: [
                        const Icon(Icons.flag_outlined, size: 27),
                        const SizedBox(width: 12),
                        const Expanded(
                            child: Text(
                                'Belum ada target. Buat tujuan tabungan pertamamu.',
                                style: TextStyle(fontWeight: FontWeight.w800))),
                        TextButton(
                            onPressed: () => onOpenTab(1),
                            child: const Text('Buat'))
                      ]))
                  : SizedBox(
                      height: 305 + (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 2) * 160,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) => SizedBox(
                          width: MediaQuery.sizeOf(context).width * .76,
                          child: _GoalPreview(goal: items[index], hidden: hidden, onDeposit: () => onAdd(
                            type: TransactionType.deposit, goalId: items[index].id)),
                        ),
                      ),
                    )
            ),
            const SizedBox(height: 20),
            NeoSectionTitle('HABIT HARI INI', trailing: _HomeLink(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HabitsPage())), label: 'Buka')),
            const SizedBox(height: 8),
            ref.watch(habitsProvider).when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => NeoErrorCard(onRetry: () => ref.invalidate(habitsProvider)),
              data: (habits) {
                final today = DateTime.now();
                final scheduled = habits.where((habit) => habit.isActive && habit.isOpportunity(today)).toList();
                final done = scheduled.where((habit) => habit.isComplete(today)).length;
                final active = habits.where((habit) => habit.isActive).length;
                return NeoCard(color: palette.highlight, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(scheduled.isEmpty ? 'Tidak ada jadwal habit hari ini.' : '$done / ${scheduled.length} habit selesai hari ini', style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  NeoProgressBar(progress: scheduled.isEmpty ? 0 : done / scheduled.length),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    NeoTag('$active AKTIF', color: palette.surface),
                    NeoTag('${scheduled.length - done} BELUM SELESAI', color: palette.surface),
                    NeoTag('$done SELESAI', color: palette.surface),
                  ]),
                  if (scheduled.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final habit in scheduled.take(2))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: IconButton(
                          tooltip: habit.isComplete(today) ? 'Batalkan selesai ${habit.name}' : 'Tandai selesai ${habit.name}',
                          icon: Icon(habit.isComplete(today) ? Icons.check_circle_outline : Icons.circle_outlined),
                          onPressed: () => toggleHabitCompletion(context, ref, habit, today),
                        ),
                        title: Text(habit.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(habit.isComplete(today) ? 'Selesai' : 'Belum selesai'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HabitCheckinsPage(habitId: habit.id, habitName: habit.name))),
                      ),
                    const Text('Tombol lingkaran mencatat selesai; ketuk nama untuk check-in. Check-in tidak otomatis menandai selesai.', style: TextStyle(fontSize: 11)),
                  ],
                ]));
              },
            ),
            const SizedBox(height: 20),
            NeoSectionTitle('TRANSAKSI TERBARU',
                trailing: _HomeLink(
                    onPressed: () => onOpenTab(2),
                    label: 'Lihat semua')),
            const SizedBox(height: 8),
            transactions.when(
              loading: () => const NeoCard(child: LinearProgressIndicator()),
              error: (error, stack) => _InlineError(
                  onRetry: () => ref.invalidate(transactionsProvider)),
              data: (items) => items.isEmpty
                  ? NeoCard(
                      color: palette.highlight,
                      child: const Text(
                          'Belum ada transaksi. Catat pemasukan atau pengeluaran pertama.',
                          style: TextStyle(fontWeight: FontWeight.w800)))
                  : Column(children: [
                      for (final item in items.take(4))
                        Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: NeoCard(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 2),
                                child: TransactionTile(
                                    transaction: item, hidden: hidden)))
                    ]),
            ),
            const SizedBox(height: 14),
            NeoCard(shadow: false, padding: EdgeInsets.zero, child: ExpansionTile(
              title: const Text('Ringkasan keuangan lain', style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('Mingguan, pemasukan, dan anggaran'),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
            const SizedBox(height: 20),
            NeoSectionTitle('SUMBER PEMASUKAN',
                trailing: NeoTag('BULAN INI', color: palette.primary)),
            const SizedBox(height: 8),
            sources.when(
                loading: () => const NeoCard(child: LinearProgressIndicator()),
                error: (error, stack) => _InlineError(
                    onRetry: () => ref.invalidate(incomeSourcesProvider)),
                data: (items) => items.isEmpty
                    ? NeoCard(
                        child: Text(
                            'Belum ada pemasukan yang dicatat bulan ini.',
                            style: TextStyle(color: palette.muted)))
                    : NeoCard(
                        child: Column(children: [
                        for (var index = 0; index < items.length; index++) ...[
                          Row(children: [
                            Expanded(
                                child: Text(items[index].name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800))),
                            Text(
                                hidden
                                    ? '••••••'
                                    : formatRupiah(items[index].amount),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900))
                          ]),
                          if (index < items.length - 1)
                            const Divider(height: 17),
                        ]
                      ]))),
            const SizedBox(height: 20),
            NeoSectionTitle('ANGGARAN TERPILIH', trailing: TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Scaffold(appBar: AppBar(title: const Text('BUDGET PLANNER')), body: const BudgetPage()))), child: const Text('Lihat'))),
            const SizedBox(height: 8),
            ref.watch(budgetsProvider).when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => NeoErrorCard(onRetry: () => ref.invalidate(budgetsProvider)),
              data: (lines) {
                final configured = lines.where((line) => line.limit > 0).toList();
                final spent = configured.fold<int>(0, (sum, line) => sum + line.spent);
                final limit = configured.fold<int>(0, (sum, line) => sum + line.limit);
                return NeoCard(color: palette.accent, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(configured.isEmpty ? 'Belum ada anggaran yang diatur.' : '${hidden ? '••••' : formatRupiah(spent)} / ${hidden ? '••••' : formatRupiah(limit)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8), NeoProgressBar(progress: limit == 0 ? 0 : spent / limit),
                ]));
              },
            ),
              ],
            )),
            const SizedBox(height: 9),
            Text(
                'Catatan offline di perangkat ini; bukan saldo rekening atau layanan pembayaran.',
                style: TextStyle(color: palette.muted, fontSize: 11)),
          ]),
    );
  }
}

/// High-contrast action against a known light surface in all four themes.
class _HomeLink extends StatelessWidget {
  const _HomeLink({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = NeoPalette.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: p.text,
        backgroundColor: p.surface,
        side: BorderSide(color: p.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: TextStyle(color: p.text, fontWeight: FontWeight.w800)),
    );
  }
}

/// Both pillars use identical hierarchy and independently loaded data.
class _BalancedOverview extends StatelessWidget {
  const _BalancedOverview({required this.habits, required this.summary, required this.goals,
    required this.hidden, required this.onHabit, required this.onSaving});
  final AsyncValue<List<Habit>> habits;
  final AsyncValue<SavingsSummary> summary;
  final AsyncValue<List<SavingGoal>> goals;
  final bool hidden;
  final VoidCallback onHabit, onSaving;

  @override
  Widget build(BuildContext context) {
    final p = NeoPalette.of(context);
    final today = DateTime.now();
    final habitText = habits.when(
      loading: () => 'Memuat…', error: (_, __) => 'Habit belum dapat dimuat',
      data: (items) {
        final scheduled = items.where((h) => h.isActive && h.isOpportunity(today)).toList();
        final done = scheduled.where((h) => h.isComplete(today)).length;
        return '$done / ${scheduled.length} selesai hari ini';
      });
    final moneyText = summary.when(
      loading: () => 'Memuat…', error: (_, __) => 'Saldo belum dapat dimuat',
      data: (value) => hidden ? '••••••' : formatRupiah(value.totalAssets));
    final goalText = goals.when(
      loading: () => 'Memuat tujuan…', error: (_, __) => 'Tujuan belum dapat dimuat',
      data: (items) => '${items.where((g) => g.progress >= 1).length} / ${items.length} tujuan tercapai');
    final habitProgress = habits.valueOrNull == null ? null : () {
      final scheduled = habits.valueOrNull!.where((h) => h.isActive && h.isOpportunity(today)).toList();
      return scheduled.isEmpty ? 0.0 : scheduled.where((h) => h.isComplete(today)).length / scheduled.length;
    }();
    final goalProgress = goals.valueOrNull == null ? null : () {
      final items = goals.valueOrNull!;
      final target = items.fold<int>(0, (sum, goal) => sum + goal.targetAmount);
      final allocated = items.fold<int>(0, (sum, goal) => sum + goal.allocatedAmount);
      return target == 0 ? 0.0 : allocated / target;
    }();
    Widget tile(String title, String value, String detail, IconData icon, Color color, Color background, double? progress, VoidCallback onTap) =>
      NeoCard(color: background, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(NeoTokens.controlRadius)), child: Icon(icon, color: p.text)), const SizedBox(width: 8), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium))]),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4), Text(detail, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 10),
        if (progress == null) const LinearProgressIndicator() else NeoProgressBar(progress: progress, color: color),
        const SizedBox(height: 6),
        _HomeLink(onPressed: onTap, label: 'Lihat semua'),
      ]));
    return LayoutBuilder(builder: (context, constraints) {
      final h = tile('HABIT', habitText, 'Kebiasaan & check-in', Icons.checklist_rounded, p.primary, p.accent, habitProgress, onHabit);
      final s = tile('SAVING', moneyText, goalText, Icons.savings_outlined, p.secondary, p.highlight, goalProgress, onSaving);
      if (constraints.maxWidth < 600) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [h, const SizedBox(height: 12), s]);
      }
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: h), const SizedBox(width: 12), Expanded(child: s)]);
    });
  }
}

class _HeroBalance extends StatelessWidget {
  const _HeroBalance({required this.summary, required this.hidden});

  final SavingsSummary summary;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    return NeoWindowCard(
      title: 'RINGKASAN KEUANGAN',
      color: palette.surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('TOTAL ASET TERCATAT',
                  style: TextStyle(
                      color: palette.text,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: .6))),
          Container(width: 42, height: 42, decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle, border: Border.all(color: palette.text, width: 2)), child: const Icon(Icons.bolt_rounded, size: 25))
        ]),
        const SizedBox(height: 7),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: summary.totalAssets.toDouble()),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(hidden ? '••••••••' : formatRupiah(value.round()),
              style: Theme.of(context).textTheme.displayLarge)),
        ),
        const SizedBox(height: 14),
        Container(height: 1, color: palette.text.withValues(alpha: .15)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: Text(
                  'Kas ${hidden ? '••••' : formatRupiah(summary.cashBalance)}',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w800))),
          Expanded(child: Text(
              'Dialokasikan ${hidden ? '••••' : formatRupiah(summary.allocatedBalance)}',
              textAlign: TextAlign.end, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
        ]),
      ]),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric(
      {required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
          FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900)))
        ])),
      ]);
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.activity, required this.hidden});
  final WeeklyFinancialActivity activity;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final palette = NeoPalette.of(context);
    final groups = [
      for (var index = 0; index < activity.days.length; index++)
        BarChartGroupData(x: index, barsSpace: 3, barRods: [
          BarChartRodData(
              toY: activity.days[index].deposits.toDouble(),
              color: palette.primary,
              width: 8,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
          BarChartRodData(
              toY: activity.days[index].expenses.toDouble(),
              color: palette.secondary,
              width: 8,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
        ])
    ];
    return NeoCard(
        child: Column(children: [
      SizedBox(
          height: 150,
          child: BarChart(BarChartData(
            barGroups: groups,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 25,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= activity.days.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                                DateFormat('E', 'id_ID')
                                    .format(activity.days[index].date),
                                style: TextStyle(
                                    color: palette.text,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800)));
                      })),
            ),
          ))),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(
            child: _Legend(
                color: palette.primary,
                label: 'Setoran ${hidden ? '••••' : formatRupiah(activity.deposits)}')),
        const SizedBox(width: 8),
        Expanded(
            child: _Legend(
                color: palette.secondary,
                label: 'Keluar ${hidden ? '••••' : formatRupiah(activity.expenses)}')),
      ]),
      const SizedBox(height: 6),
      Text(
          'Minggu lalu: setoran ${hidden ? '••••' : formatRupiah(activity.previousDeposits)} · keluar ${hidden ? '••••' : formatRupiah(activity.previousExpenses)}',
          style: TextStyle(color: palette.muted, fontSize: 12),
          textAlign: TextAlign.center),
    ]));
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
                color: color,
                border: Border.all(
                    color: NeoPalette.of(context).border, width: 1))),
        const SizedBox(width: 5),
        Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)))
      ]);
}

class _GoalPreview extends StatelessWidget {
  const _GoalPreview({required this.goal, required this.hidden, required this.onDeposit});
  final SavingGoal goal;
  final bool hidden;
  final VoidCallback onDeposit;
  @override
  Widget build(BuildContext context) => NeoCard(
      padding: EdgeInsets.zero,
      color: NeoPalette.of(context).surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GoalCover(path: goal.coverPhotoPath, name: goal.name, height: 64),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(goal.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium)),
              NeoTag('${(goal.progress * 100).round()}%')
            ]),
            const SizedBox(height: 8),
            Text(
                hidden ? '•••• / ••••' : '${formatRupiah(goal.allocatedAmount)} / ${formatRupiah(goal.targetAmount)}',
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            NeoProgressBar(progress: goal.progress),
            const SizedBox(height: 5),
            Text(hidden ? 'Sisa ••••' : 'Sisa ${formatRupiah(goal.remaining)}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 9),
            Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                    onPressed: onDeposit,
                    icon: const Icon(Icons.add),
                    label: const Text('Setor'))),
          ]),
        ),
      ]));
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => NeoCard(
      color: NeoPalette.of(context).secondary,
      child: Row(children: [
        const Expanded(
            child: Text('Data gagal dimuat. Coba lagi.',
                style: TextStyle(fontWeight: FontWeight.w800))),
        IconButton(
            tooltip: 'Coba lagi',
            onPressed: onRetry,
            icon: const Icon(Icons.refresh))
      ]));
}

class _SettingsPage extends ConsumerWidget {
  const _SettingsPage(
      {required this.onOpenCenter,
      required this.onOpenBudget,
      required this.onOpenActivity,
      required this.onOpenSimulator,
      required this.onOpenHabits,
      required this.onOpenBackup});
  final VoidCallback onOpenCenter;
  final VoidCallback onOpenBudget;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenSimulator;
  final VoidCallback onOpenHabits;
  final VoidCallback onOpenBackup;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = NeoPalette.of(context);
    return ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
        children: [
          Text('MORE ⚡', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 12),
          NeoButton(onPressed: onOpenCenter, icon: Icons.search, label: 'Cari di pusat fitur'),
          const SizedBox(height: 6),
          Text('Semua alat untuk uang dan kebiasaanmu.', style: TextStyle(color: palette.muted)),
          const SizedBox(height: 16),
          Text('Pengaturan', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 14),
          NeoCard(
              child: Column(children: [
            SwitchListTile(
                title: const Text('Sembunyikan nominal',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                value: ref.watch(hideBalanceProvider),
                onChanged: (value) =>
                    ref.read(hideBalanceProvider.notifier).state = value,
                activeThumbColor: palette.primary),
          ])),
          const SizedBox(height: 13),
          NeoCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('TEMA WARNA', style: TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              ref.watch(neoThemeVariantProvider).when(
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => TextButton(onPressed: () => ref.invalidate(neoThemeVariantProvider), child: const Text('Coba muat tema lagi')),
                data: (selected) => Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final variant in NeoThemeVariant.values)
                    ChoiceChip(
                      label: Text(variant.label),
                      selected: selected == variant,
                      avatar: Row(mainAxisSize: MainAxisSize.min, children: [
                        for (final color in [NeoPalette.forVariant(variant).primary, NeoPalette.forVariant(variant).secondary])
                          Container(width: 9, height: 18, decoration: BoxDecoration(color: color, border: Border.all(color: palette.border))),
                      ]),
                      onSelected: (_) async {
                        try {
                          await ref.read(appSettingsRepositoryProvider).setThemeVariant(variant);
                          ref.invalidate(neoThemeVariantProvider);
                        } catch (_) {
                          if (context.mounted) { showNeoMessage(context, 'Tema belum dapat disimpan. Coba lagi.'); }
                        }
                      },
                    ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 13),
          Text('Alat pilihan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          NeoCard(padding: EdgeInsets.zero, shadow: false, child: Column(children: [
            ListTile(leading: const Icon(Icons.pie_chart_outline), title: const Text('Budget Planner'), subtitle: const Text('Anggaran bulanan'), trailing: const Icon(Icons.chevron_right), onTap: onOpenBudget),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.receipt_long_outlined), title: const Text('Riwayat transaksi'), subtitle: const Text('Pemasukan dan pengeluaran'), trailing: const Icon(Icons.chevron_right), onTap: onOpenActivity),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.calculate_outlined), title: const Text('Simulasi tabungan'), subtitle: const Text('Rencanakan target'), trailing: const Icon(Icons.chevron_right), onTap: onOpenSimulator),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.checklist_rounded), title: const Text('Habit tracker'), subtitle: const Text('Kebiasaan dan pengingat'), trailing: const Icon(Icons.chevron_right), onTap: onOpenHabits),
            const Divider(height: 1),
            ListTile(leading: const Icon(Icons.backup_outlined), title: const Text('Backup & restore'), subtitle: const Text('Kelola data dan foto'), trailing: const Icon(Icons.chevron_right), onTap: onOpenBackup),
          ])),
          const SizedBox(height: 24),
          NeoCard(
              color: palette.highlight,
              child: const Text(
                  'Colpad Savings adalah pencatat lokal. Aplikasi tidak menyimpan uang dan tidak terhubung ke rekening bank.',
                  style: TextStyle(fontWeight: FontWeight.w800))),
          const SizedBox(height: 13),
          NeoCard(shadow: false, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('BELUM TERSEDIA', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Recurring Expenses belum diimplementasikan. Mode alarm tersedia di Sound Settings.', style: TextStyle(color: palette.muted, fontSize: 12)),
          ])),
          const SizedBox(height: 13),
          Text('By Colpad ⚡',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: palette.muted, fontWeight: FontWeight.w900)),
        ]);
  }
}
