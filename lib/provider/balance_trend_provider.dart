import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/model/expence_log.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BalancePoint {
  final DateTime date;
  final double balance;
  final double delta; // +amount for credit, -amount for debit
  final ExpenseLog log;

  const BalancePoint({
    required this.date,
    required this.balance,
    required this.delta,
    required this.log,
  });
}

/// Reconstructs the running account balance after each transaction.
///
/// Accounts only store their CURRENT balance, not history — so this works
/// backwards: it takes the account's current balance, subtracts the net
/// effect of every log tied to that account to find the starting balance,
/// then walks forward through logs in chronological order re-applying each
/// one to build the point-by-point trajectory. The last point always equals
/// the account's actual current balance.
///
/// accountId == null combines all accounts into one trend line (summed
/// starting balance, transactions from every account interleaved by date).
final balanceTrendProvider = Provider.family<AsyncValue<List<BalancePoint>>, int?>(
  (ref, accountId) {
    final logsAsync = ref.watch(expenseLogsProvider);
    final accountsAsync = ref.watch(accountsProvider);

    return logsAsync.whenData((logs) {
      final accounts = accountsAsync.value ?? const [];
      if (accounts.isEmpty) return const [];

      // Filter logs to the selected account (or all, if null)
      final relevantLogs = accountId == null
          ? logs
          : logs.where((l) => l.accountId == accountId).toList();

      if (relevantLogs.isEmpty) return const [];

      // Sort chronologically — oldest first, so we can walk forward
      final sorted = [...relevantLogs]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Current total balance across the relevant account(s)
      final currentBalance = accountId == null
          ? accounts.fold(0.0, (sum, a) => sum + a.balance)
          : accounts.firstWhere((a) => a.id == accountId).balance;

      // Net effect of every relevant log = sum(credits) - sum(debits)
      final netEffect = sorted.fold(0.0, (sum, log) {
        final delta = isDebitType(log.transactionType) ? -log.amount : log.amount;
        return sum + delta;
      });

      // Starting balance = current − net effect of everything that happened since
      final startingBalance = currentBalance - netEffect;

      final points = <BalancePoint>[];
      double running = startingBalance;

      for (final log in sorted) {
        final delta = isDebitType(log.transactionType) ? -log.amount : log.amount;
        running += delta;
        points.add(BalancePoint(
          date: log.createdAt,
          balance: running,
          delta: delta,
          log: log,
        ));
      }

      return points;
    });
  },
);