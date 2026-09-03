import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/model/expence_log.dart';
import 'package:ExpTrack/provider/categories_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:ExpTrack/provider/users_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategorySpend {
  final int categoryId;
  final String categoryName;
  final double amount;
  final double percentOfTotal;
  final double momChangePercent;
  final int transactionCount;

  const CategorySpend({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percentOfTotal,
    required this.momChangePercent,
    required this.transactionCount,
  });
}

class DayPoint {
  final DateTime date;
  final double amount;

  const DayPoint({required this.date, required this.amount});
}

class WeekdaySpend {
  final int weekday; // 1 = Monday .. 7 = Sunday
  final double amount;

  const WeekdaySpend({required this.weekday, required this.amount});
}

class PersonBalance {
  final int userId;
  final String userName;
  final double pendingAmount;
  final double settledAmount;
  final int pendingCount;

  const PersonBalance({
    required this.userId,
    required this.userName,
    required this.pendingAmount,
    required this.settledAmount,
    required this.pendingCount,
  });
}

class AnalyticsSummary {
  final double todaySpent;
  final double weekSpent;
  final double monthSpent;
  final double yearSpent;
  final double todayReceived;
  final double weekReceived;
  final double monthReceived;
  final double netCashFlowMonth;
  final double avgDailySpendThisWeek;
  final double avgTransactionAmount;
  final int transactionCountToday;
  final int transactionCountWeek;
  final int transactionCountMonth;
  final DayPoint? highestSpendingDay;
  final ExpenseLog? highestSingleExpense;
  final double momChangePercent;

  final List<CategorySpend> categoryBreakdownThisMonth;
  final CategorySpend? topCategoryMonth;

  final List<WeekdaySpend> spendingByWeekday;
  final int? highestSpendingWeekday;

  final List<DayPoint> last30DaysTrend;

  final double totalPendingOwed;
  final double totalSettled;
  final List<PersonBalance> personBreakdown;

  final List<String> insights;

  const AnalyticsSummary({
    required this.todaySpent,
    required this.weekSpent,
    required this.monthSpent,
    required this.yearSpent,
    required this.todayReceived,
    required this.weekReceived,
    required this.monthReceived,
    required this.netCashFlowMonth,
    required this.avgDailySpendThisWeek,
    required this.avgTransactionAmount,
    required this.transactionCountToday,
    required this.transactionCountWeek,
    required this.transactionCountMonth,
    required this.highestSpendingDay,
    required this.highestSingleExpense,
    required this.momChangePercent,
    required this.categoryBreakdownThisMonth,
    required this.topCategoryMonth,
    required this.spendingByWeekday,
    required this.highestSpendingWeekday,
    required this.last30DaysTrend,
    required this.totalPendingOwed,
    required this.totalSettled,
    required this.personBreakdown,
    required this.insights,
  });

  static const empty = AnalyticsSummary(
    todaySpent: 0,
    weekSpent: 0,
    monthSpent: 0,
    yearSpent: 0,
    todayReceived: 0,
    weekReceived: 0,
    monthReceived: 0,
    netCashFlowMonth: 0,
    avgDailySpendThisWeek: 0,
    avgTransactionAmount: 0,
    transactionCountToday: 0,
    transactionCountWeek: 0,
    transactionCountMonth: 0,
    highestSpendingDay: null,
    highestSingleExpense: null,
    momChangePercent: 0,
    categoryBreakdownThisMonth: [],
    topCategoryMonth: null,
    spendingByWeekday: [],
    highestSpendingWeekday: null,
    last30DaysTrend: [],
    totalPendingOwed: 0,
    totalSettled: 0,
    personBreakdown: [],
    insights: [],
  );
}

final analyticsProvider = Provider<AsyncValue<AnalyticsSummary>>((ref) {
  final logsAsync = ref.watch(expenseLogsProvider);
  final categoriesAsync = ref.watch(categoriesProvider);
  final usersAsync = ref.watch(usersProvider);

  return logsAsync.whenData((logs) {
    final categoryNameById = <int, String>{
      for (final c in categoriesAsync.value ?? const [])
        if (c.id != null) c.id!: c.name,
    };
    final userNameById = <int, String>{
      for (final u in usersAsync.value ?? const [])
        if (u.id != null) u.id!: u.name,
    };

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfYear = DateTime(now.year, 1, 1);
    final startOfLastMonth = DateTime(now.year, now.month - 1, 1);
    final startOfThisMonthExclusive = startOfMonth;
    final last30Start = startOfToday.subtract(const Duration(days: 29));

    double todaySpent = 0, weekSpent = 0, monthSpent = 0, yearSpent = 0;
    double todayReceived = 0, weekReceived = 0, monthReceived = 0;
    double lastMonthSpent = 0;
    int todayCount = 0, weekCount = 0, monthCount = 0;
    double totalSpentAllTime = 0;
    int totalTransactionsAllTime = 0;

    final categoryTotalsMonth = <int, double>{};
    final categoryCountsMonth = <int, int>{};
    final categoryTotalsLastMonth = <int, double>{};

    final dayTotalsThisMonth = <DateTime, double>{};
    final weekdayTotals = <int, double>{for (var i = 1; i <= 7; i++) i: 0.0};
    final last30Totals = <DateTime, double>{};

    ExpenseLog? highestExpenseThisMonth;

    double totalPendingOwed = 0;
    double totalSettled = 0;
    final personPending = <int, double>{};
    final personSettled = <int, double>{};
    final personPendingCount = <int, int>{};

    for (final log in logs) {
      final debit = isDebitType(log.transactionType);
      final inToday = !log.createdAt.isBefore(startOfToday);
      final inWeek = !log.createdAt.isBefore(startOfWeek);
      final inMonth = !log.createdAt.isBefore(startOfMonth);
      final inYear = !log.createdAt.isBefore(startOfYear);
      final inLastMonth = !log.createdAt.isBefore(startOfLastMonth) &&
          log.createdAt.isBefore(startOfThisMonthExclusive);
      final inLast30 = !log.createdAt.isBefore(last30Start);

      if (debit) {
        totalSpentAllTime += log.amount;
        totalTransactionsAllTime++;

        if (inToday) {
          todaySpent += log.amount;
          todayCount++;
        }
        if (inWeek) weekSpent += log.amount;
        if (inMonth) {
          monthSpent += log.amount;
          monthCount++;

          categoryTotalsMonth.update(log.categoryId, (v) => v + log.amount,
              ifAbsent: () => log.amount);
          categoryCountsMonth.update(log.categoryId, (v) => v + 1, ifAbsent: () => 1);

          final dayKey = DateTime(log.createdAt.year, log.createdAt.month, log.createdAt.day);
          dayTotalsThisMonth.update(dayKey, (v) => v + log.amount, ifAbsent: () => log.amount);

          weekdayTotals.update(log.createdAt.weekday, (v) => v + log.amount);

          if (highestExpenseThisMonth == null || log.amount > highestExpenseThisMonth.amount) {
            highestExpenseThisMonth = log;
          }
        }
        if (inYear) yearSpent += log.amount;
        if (inLastMonth) {
          lastMonthSpent += log.amount;
          categoryTotalsLastMonth.update(log.categoryId, (v) => v + log.amount,
              ifAbsent: () => log.amount);
        }
        if (inLast30) {
          final dayKey = DateTime(log.createdAt.year, log.createdAt.month, log.createdAt.day);
          last30Totals.update(dayKey, (v) => v + log.amount, ifAbsent: () => log.amount);
        }

        if (log.userId != null) {
          if (log.isSettled) {
            totalSettled += log.amount;
            personSettled.update(log.userId!, (v) => v + log.amount, ifAbsent: () => log.amount);
          } else {
            totalPendingOwed += log.amount;
            personPending.update(log.userId!, (v) => v + log.amount, ifAbsent: () => log.amount);
            personPendingCount.update(log.userId!, (v) => v + 1, ifAbsent: () => 1);
          }
        }
      } else {
        if (inToday) todayReceived += log.amount;
        if (inWeek) weekReceived += log.amount;
        if (inMonth) monthReceived += log.amount;
      }
    }

    final categoryBreakdown = categoryTotalsMonth.entries.map((e) {
      final amount = e.value;
      final percent = monthSpent > 0 ? (amount / monthSpent) * 100 : 0.0;
      final lastMonthAmount = categoryTotalsLastMonth[e.key] ?? 0;
      final mom = lastMonthAmount > 0
          ? ((amount - lastMonthAmount) / lastMonthAmount) * 100
          : (amount > 0 ? 100.0 : 0.0);
      return CategorySpend(
        categoryId: e.key,
        categoryName: categoryNameById[e.key] ?? 'Unknown',
        amount: amount,
        percentOfTotal: percent,
        momChangePercent: mom,
        transactionCount: categoryCountsMonth[e.key] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final topCategory = categoryBreakdown.isNotEmpty ? categoryBreakdown.first : null;

    DayPoint? highestDay;
    if (dayTotalsThisMonth.isNotEmpty) {
      final topEntry =
          dayTotalsThisMonth.entries.reduce((a, b) => a.value >= b.value ? a : b);
      highestDay = DayPoint(date: topEntry.key, amount: topEntry.value);
    }

    final weekdayList = weekdayTotals.entries
        .map((e) => WeekdaySpend(weekday: e.key, amount: e.value))
        .toList()
      ..sort((a, b) => a.weekday.compareTo(b.weekday));
    int? highestWeekday;
    if (weekdayTotals.values.any((v) => v > 0)) {
      highestWeekday =
          weekdayTotals.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    }

    final trend = <DayPoint>[];
    for (int i = 0; i < 30; i++) {
      final day = last30Start.add(Duration(days: i));
      trend.add(DayPoint(date: day, amount: last30Totals[day] ?? 0));
    }

    final personIds = {...personPending.keys, ...personSettled.keys};
    final personBreakdown = personIds.map((id) {
      return PersonBalance(
        userId: id,
        userName: userNameById[id] ?? 'Unknown',
        pendingAmount: personPending[id] ?? 0,
        settledAmount: personSettled[id] ?? 0,
        pendingCount: personPendingCount[id] ?? 0,
      );
    }).toList()
      ..sort((a, b) => b.pendingAmount.compareTo(a.pendingAmount));

    final momChange = lastMonthSpent > 0
        ? ((monthSpent - lastMonthSpent) / lastMonthSpent) * 100
        : (monthSpent > 0 ? 100.0 : 0.0);

    final daysElapsedThisWeek = now.weekday;
    final avgDaily = daysElapsedThisWeek > 0 ? weekSpent / daysElapsedThisWeek : 0.0;
    final avgTransaction =
        totalTransactionsAllTime > 0 ? totalSpentAllTime / totalTransactionsAllTime : 0.0;

    final insights = <String>[];

    if (lastMonthSpent > 0) {
      final direction = momChange >= 0 ? 'more' : 'less';
      insights.add(
          'You spent ${momChange.abs().toStringAsFixed(1)}% $direction this month than last month.');
    }
    if (topCategory != null) {
      insights.add(
          '${topCategory.categoryName} is your top spending category this month at ₹${topCategory.amount.toStringAsFixed(0)} (${topCategory.percentOfTotal.toStringAsFixed(0)}% of total).');
    }
    for (final cat in categoryBreakdown) {
      if (cat.momChangePercent >= 30 && cat.amount > 0) {
        insights.add(
            'Your ${cat.categoryName} spending is up ${cat.momChangePercent.toStringAsFixed(0)}% compared to last month.');
      }
    }
    if (highestWeekday != null) {
      const weekdayNames = [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
      ];
      insights.add('You tend to spend the most on ${weekdayNames[highestWeekday - 1]}s.');
    }
    if (totalPendingOwed > 0) {
      insights.add(
          'You have ₹${totalPendingOwed.toStringAsFixed(0)} in unsettled shared expenses.');
    }
    if (highestExpenseThisMonth != null) {
      insights.add(
          'Your largest single expense this month was ₹${highestExpenseThisMonth.amount.toStringAsFixed(0)}.');
    }

    return AnalyticsSummary(
      todaySpent: todaySpent,
      weekSpent: weekSpent,
      monthSpent: monthSpent,
      yearSpent: yearSpent,
      todayReceived: todayReceived,
      weekReceived: weekReceived,
      monthReceived: monthReceived,
      netCashFlowMonth: monthReceived - monthSpent,
      avgDailySpendThisWeek: avgDaily,
      avgTransactionAmount: avgTransaction,
      transactionCountToday: todayCount,
      transactionCountWeek: weekCount,
      transactionCountMonth: monthCount,
      highestSpendingDay: highestDay,
      highestSingleExpense: highestExpenseThisMonth,
      momChangePercent: momChange,
      categoryBreakdownThisMonth: categoryBreakdown,
      topCategoryMonth: topCategory,
      spendingByWeekday: weekdayList,
      highestSpendingWeekday: highestWeekday,
      last30DaysTrend: trend,
      totalPendingOwed: totalPendingOwed,
      totalSettled: totalSettled,
      personBreakdown: personBreakdown,
      insights: insights,
    );
  });
});