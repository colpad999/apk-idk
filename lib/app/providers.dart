import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_settings_repository.dart';
import 'theme/neo_theme.dart';
import '../data/goal_repository.dart';
import '../data/habit_repository.dart';
import '../data/habit_checkin_repository.dart';
import '../data/habit_counter_repository.dart';
import '../data/life_repository.dart';
import '../data/planning_repository.dart';
import '../data/savings_database.dart';
import '../data/savings_transaction.dart';
import '../data/transaction_repository.dart';
import '../data/wishlist_repository.dart';
import '../data/saving_challenge_repository.dart';
import '../data/money_journal_repository.dart';
import '../services/goal_photo_storage.dart';
import '../services/backup_service.dart';
import '../services/google_drive_backup_service.dart';
import '../services/habit_notification_service.dart';

final savingsDatabaseProvider = Provider<SavingsDatabase>((ref) {
  final database = SavingsDatabase();
  ref.onDispose(database.close);
  return database;
});

final transactionRepositoryProvider = Provider<TransactionRepository>(
    (ref) => TransactionRepository(ref.watch(savingsDatabaseProvider)));
final planningRepositoryProvider = Provider<PlanningRepository>(
    (ref) => PlanningRepository(ref.watch(savingsDatabaseProvider)));
final goalRepositoryProvider = Provider<GoalRepository>(
    (ref) => GoalRepository(ref.watch(savingsDatabaseProvider)));
final appSettingsRepositoryProvider = Provider<AppSettingsRepository>(
    (ref) => AppSettingsRepository(ref.watch(savingsDatabaseProvider)));
final localProfileProvider = FutureProvider<LocalProfile>((ref) => ref.watch(appSettingsRepositoryProvider).profile());
final habitRepositoryProvider = Provider<HabitRepository>(
    (ref) => HabitRepository(ref.watch(savingsDatabaseProvider)));

final habitsProvider = FutureProvider<List<Habit>>(
    (ref) => ref.watch(habitRepositoryProvider).list());
final habitProvider = FutureProvider.family<Habit?, int>(
    (ref, id) async {
  // Reuse the dashboard query so completions/edits refresh every open page.
  final habits = await ref.watch(habitsProvider.future);
  for (final habit in habits) {
    if (habit.id == id) return habit;
  }
  return null;
});

final habitNotificationGatewayProvider =
    Provider<HabitNotificationGateway>((ref) => AndroidHabitNotificationGateway());
final habitNotificationServiceProvider =
    Provider<HabitNotificationService>((ref) {
  final service = HabitNotificationService(
    repository: ref.watch(habitRepositoryProvider),
    settings: ref.watch(appSettingsRepositoryProvider),
    gateway: ref.watch(habitNotificationGatewayProvider),
  );
  ref.onDispose(() => service.onHabitSelected = null);
  return service;
});
final habitNotificationsEnabledProvider = FutureProvider<bool>((ref) =>
    ref.watch(appSettingsRepositoryProvider).habitNotificationsEnabled());

final goalPhotoStorageProvider = Provider<GoalPhotoStorage>((ref) {
  final storage = GoalPhotoStorage();
  ref.watch(goalRepositoryProvider); // Keep repository lifetime explicit.
  return storage;
});
final googleDriveBackupProvider = ChangeNotifierProvider<GoogleDriveBackupService>((ref) {
  final service = GoogleDriveBackupService(backup: BackupService(
    database: ref.watch(savingsDatabaseProvider),
    photos: ref.watch(goalPhotoStorageProvider),
  ));
  return service;
});
final savingGoalsProvider = FutureProvider<List<SavingGoal>>(
    (ref) => ref.watch(goalRepositoryProvider).list());
final savingGoalProvider = FutureProvider.family<SavingGoal?, int>((ref, id) async {
  final goals = await ref.watch(savingGoalsProvider.future);
  for (final goal in goals) {
    if (goal.id == id) return goal;
  }
  return null;
});
final goalAllocationsProvider =
    FutureProvider.family<List<GoalAllocationEntry>, int>((ref, id) async {
  await ref.watch(savingGoalsProvider.future);
  return ref.watch(goalRepositoryProvider).allocations(id);
});

final budgetMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});
final budgetsProvider = FutureProvider<List<BudgetLine>>((ref) => ref
    .watch(planningRepositoryProvider)
    .budgetsForMonth(ref.watch(budgetMonthProvider)));
final incomeSourcesProvider = FutureProvider<List<IncomeSourceTotal>>((ref) {
  final now = DateTime.now();
  return ref.watch(planningRepositoryProvider).incomeTotals(
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month + 1));
});
final transactionsProvider = FutureProvider<List<SavingsTransaction>>(
    (ref) => ref.watch(transactionRepositoryProvider).listLatest());
final weeklyActivityProvider = FutureProvider<WeeklyFinancialActivity>((ref) =>
    ref.watch(transactionRepositoryProvider).weeklyActivity(DateTime.now()));
final savingsSummaryProvider = FutureProvider<SavingsSummary>(
    (ref) => ref.watch(transactionRepositoryProvider).summary());

final hideBalanceProvider = StateProvider<bool>((ref) => false);

final lifeRepositoryProvider = Provider<LifeRepository>(
    (ref) => LifeRepository(ref.watch(savingsDatabaseProvider)));
final lifeEntriesProvider = FutureProvider<List<LifeEntry>>(
    (ref) => ref.watch(lifeRepositoryProvider).list());

final habitCheckinRepositoryProvider = Provider<HabitCheckinRepository>(
    (ref) => HabitCheckinRepository(ref.watch(savingsDatabaseProvider)));
final habitCheckinsProvider = FutureProvider.family<List<HabitCheckin>, int>(
    (ref, id) => ref.watch(habitCheckinRepositoryProvider).list(id));

final habitCounterRepositoryProvider = Provider<HabitCounterRepository>(
    (ref) => HabitCounterRepository(ref.watch(savingsDatabaseProvider)));
final habitCounterProvider = FutureProvider.family<HabitCounter?, int>(
    (ref, id) => ref.watch(habitCounterRepositoryProvider).get(id));
final habitCounterHistoryProvider = FutureProvider.family<List<CounterDay>, int>(
    (ref, id) => ref.watch(habitCounterRepositoryProvider).history(id));

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) => WishlistRepository(ref.watch(savingsDatabaseProvider)));
final wishlistProvider = FutureProvider<List<WishlistItem>>((ref) => ref.watch(wishlistRepositoryProvider).list());

final savingChallengeRepositoryProvider = Provider<SavingChallengeRepository>((ref) => SavingChallengeRepository(ref.watch(savingsDatabaseProvider)));
final savingChallengesProvider = FutureProvider<List<SavingChallenge>>((ref) async {
  await ref.watch(savingGoalsProvider.future);
  return ref.watch(savingChallengeRepositoryProvider).list();
});

final moneyJournalRepositoryProvider = Provider<MoneyJournalRepository>((ref) => MoneyJournalRepository(ref.watch(savingsDatabaseProvider)));
final moneyJournalProvider = FutureProvider<List<MoneyJournalEntry>>((ref) => ref.watch(moneyJournalRepositoryProvider).list());
final financialMonthProvider = FutureProvider.family<List<SavingsTransaction>, DateTime>((ref, month) => ref.watch(transactionRepositoryProvider).forMonth(month));

final neoThemeVariantProvider = FutureProvider<NeoThemeVariant>((ref) => ref.watch(appSettingsRepositoryProvider).themeVariant());
