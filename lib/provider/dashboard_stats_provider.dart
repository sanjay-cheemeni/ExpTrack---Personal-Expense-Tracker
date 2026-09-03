import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/provider/categories_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum StatsPeriod { day, week, month }

extension StatsPeriodLabel on StatsPeriod {
  String get label => switch (this) {
        StatsPeriod.day => 'Today',
        StatsPeriod.week => 'This Week',
        StatsPeriod.month => 'This Month',
      };
}

class DashboardStatsParams {
  final int? accountId; // null = all accounts
  final StatsPeriod period;

  const DashboardStatsParams({required this.accountId, required this.period});

  @override
  bool operator ==(Object other) =>
      other is DashboardStatsParams &&
      other.accountId == accountId &&
      other.period == period;

  @override
  int get hashCode => Object.hash(accountId, period);
}

class CategoryPercent {
  final int categoryId;
  final String categoryName;
  final double amount;
  final double percent; // 0..100, share of total spend in this period/account

  const CategoryPercent({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percent,
  });
}

class DashboardStats {
  final double totalSpent;   // for selected period + account filter
  final double totalEarned;  // for selected period + account filter
  final List<CategoryPercent> topCategories; // top 3, sorted desc
  final int transactionCountToday;  // always "today", regardless of period selector
  final int transactionCountWeek;   // always "this week", regardless of period selector

  const DashboardStats({
    required this.totalSpent,
    required this.totalEarned,
    required this.topCategories,
    required this.transactionCountToday,
    required this.transactionCountWeek,
  });

  static const empty = DashboardStats(
    totalSpent: 0,
    totalEarned: 0,
    topCategories: [],
    transactionCountToday: 0,
    transactionCountWeek: 0,
  );
}

/// Filterable dashboard stats — pass an account id (or null for all) and a
/// period. Transaction counts (today/week) are always computed regardless
/// of the period filter, since those are meant to be fixed reference points.
final dashboardStatsProvider =
    Provider.family<AsyncValue<DashboardStats>, DashboardStatsParams>((ref, params) {
  final logsAsync = ref.watch(expenseLogsProvider);
  final categoriesAsync = ref.watch(categoriesProvider);

  return logsAsync.whenData((logs) {
    final categoryNameById = <int, String>{
      for (final c in categoriesAsync.value ?? const [])
        if (c.id != null) c.id!: c.name,
    };

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    final periodStart = switch (params.period) {
      StatsPeriod.day => startOfToday,
      StatsPeriod.week => startOfWeek,
      StatsPeriod.month => startOfMonth,
    };

    double totalSpent = 0;
    double totalEarned = 0;
    int countToday = 0;
    int countWeek = 0;
    final categoryTotals = <int, double>{};

    for (final log in logs) {
      if (params.accountId != null && log.accountId != params.accountId) continue;

      final debit = isDebitType(log.transactionType);
      final inPeriod = !log.createdAt.isBefore(periodStart);
      final inToday = !log.createdAt.isBefore(startOfToday);
      final inWeek = !log.createdAt.isBefore(startOfWeek);

      if (inToday) countToday++;
      if (inWeek) countWeek++;

      if (!inPeriod) continue;

      if (debit) {
        totalSpent += log.amount;
        categoryTotals.update(log.categoryId, (v) => v + log.amount, ifAbsent: () => log.amount);
      } else {
        totalEarned += log.amount;
      }
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategories = sortedCategories.take(3).map((e) {
      final percent = totalSpent > 0 ? (e.value / totalSpent) * 100 : 0.0;
      return CategoryPercent(
        categoryId: e.key,
        categoryName: categoryNameById[e.key] ?? 'Unknown',
        amount: e.value,
        percent: percent,
      );
    }).toList();

    return DashboardStats(
      totalSpent: totalSpent,
      totalEarned: totalEarned,
      topCategories: topCategories,
      transactionCountToday: countToday,
      transactionCountWeek: countWeek,
    );
  });
});