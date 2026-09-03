import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/categories_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SlicePercent {
  final String label;
  final double amount;
  final double percent;
  final int? colorSeed; // used to pick a stable chart color

  const SlicePercent({
    required this.label,
    required this.amount,
    required this.percent,
    this.colorSeed,
  });
}

class DayBar {
  final DateTime date;
  final double amount;

  const DayBar({required this.date, required this.amount});
}

class ChartsData {
  final List<SlicePercent> accountWiseSpend; // pie: % + amount per account
  final List<SlicePercent> categoryWiseSpend; // pie: % + amount per category
  final List<DayBar> last14DaysBar; // bar: day-by-day, respects account filter
  final List<DayBar> last30DaysLine; // line: day-by-day, respects account filter
  final double highestSpend;
  final double lowestSpend; // smallest non-zero single transaction
  final DateTime? highestSpendDate;
  final DateTime? lowestSpendDate;

  const ChartsData({
    required this.accountWiseSpend,
    required this.categoryWiseSpend,
    required this.last14DaysBar,
    required this.last30DaysLine,
    required this.highestSpend,
    required this.lowestSpend,
    required this.highestSpendDate,
    required this.lowestSpendDate,
  });

  static const empty = ChartsData(
    accountWiseSpend: [],
    categoryWiseSpend: [],
    last14DaysBar: [],
    last30DaysLine: [],
    highestSpend: 0,
    lowestSpend: 0,
    highestSpendDate: null,
    lowestSpendDate: null,
  );
}

/// accountId = null means "all accounts" for the bar/line/highest-lowest blocks.
/// Pie charts (account-wise, category-wise) always show ALL accounts broken
/// down — filtering account-wise-spend by one account wouldn't make sense.
final chartsDataProvider = Provider.family<AsyncValue<ChartsData>, int?>((ref, accountId) {
  final logsAsync = ref.watch(expenseLogsProvider);
  final accountsAsync = ref.watch(accountsProvider);
  final categoriesAsync = ref.watch(categoriesProvider);

  return logsAsync.whenData((logs) {
    final accountNameById = <int, String>{
      for (final a in accountsAsync.value ?? const [])
        if (a.id != null) a.id!: a.name,
    };
    final categoryNameById = <int, String>{
      for (final c in categoriesAsync.value ?? const [])
        if (c.id != null) c.id!: c.name,
    };

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final last14Start = startOfToday.subtract(const Duration(days: 13));
    final last30Start = startOfToday.subtract(const Duration(days: 29));

    // --- Pie: account-wise spend (always across ALL accounts) ---
    final accountTotals = <int, double>{};
    // --- Pie: category-wise spend (respects account filter) ---
    final categoryTotals = <int, double>{};

    final last14Totals = <DateTime, double>{};
    final last30Totals = <DateTime, double>{};

    double highest = 0, lowest = double.infinity;
    DateTime? highestDate, lowestDate;

    for (final log in logs) {
      if (!isDebitType(log.transactionType)) continue;

      // Account-wise pie — always all accounts
      accountTotals.update(log.accountId, (v) => v + log.amount, ifAbsent: () => log.amount);

      final matchesFilter = accountId == null || log.accountId == accountId;
      if (!matchesFilter) continue;

      // Category pie — respects filter
      categoryTotals.update(log.categoryId, (v) => v + log.amount, ifAbsent: () => log.amount);

      // Bar/line series — respects filter
      final dayKey = DateTime(log.createdAt.year, log.createdAt.month, log.createdAt.day);
      if (!log.createdAt.isBefore(last14Start)) {
        last14Totals.update(dayKey, (v) => v + log.amount, ifAbsent: () => log.amount);
      }
      if (!log.createdAt.isBefore(last30Start)) {
        last30Totals.update(dayKey, (v) => v + log.amount, ifAbsent: () => log.amount);
      }

      // Highest / lowest single transaction — respects filter
      if (log.amount > highest) {
        highest = log.amount;
        highestDate = log.createdAt;
      }
      if (log.amount < lowest) {
        lowest = log.amount;
        lowestDate = log.createdAt;
      }
    }

    final accountTotalSum = accountTotals.values.fold(0.0, (a, b) => a + b);
    final accountSlices = accountTotals.entries.map((e) {
      final percent = accountTotalSum > 0 ? (e.value / accountTotalSum) * 100 : 0.0;
      return SlicePercent(
        label: accountNameById[e.key] ?? 'Unknown',
        amount: e.value,
        percent: percent,
        colorSeed: e.key,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final categoryTotalSum = categoryTotals.values.fold(0.0, (a, b) => a + b);
    final categorySlices = categoryTotals.entries.map((e) {
      final percent = categoryTotalSum > 0 ? (e.value / categoryTotalSum) * 100 : 0.0;
      return SlicePercent(
        label: categoryNameById[e.key] ?? 'Unknown',
        amount: e.value,
        percent: percent,
        colorSeed: e.key,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final bar14 = <DayBar>[];
    for (int i = 0; i < 14; i++) {
      final day = last14Start.add(Duration(days: i));
      bar14.add(DayBar(date: day, amount: last14Totals[day] ?? 0));
    }

    final line30 = <DayBar>[];
    for (int i = 0; i < 30; i++) {
      final day = last30Start.add(Duration(days: i));
      line30.add(DayBar(date: day, amount: last30Totals[day] ?? 0));
    }

    return ChartsData(
      accountWiseSpend: accountSlices,
      categoryWiseSpend: categorySlices,
      last14DaysBar: bar14,
      last30DaysLine: line30,
      highestSpend: highest == 0 ? 0 : highest,
      lowestSpend: lowest == double.infinity ? 0 : lowest,
      highestSpendDate: highestDate,
      lowestSpendDate: lowestDate,
    );
  });
});