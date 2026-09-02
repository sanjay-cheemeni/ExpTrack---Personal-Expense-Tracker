import 'package:expence_tracker/model/expence_log.dart';
import 'package:expence_tracker/provider/accounts_provider.dart';
import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseLogsNotifier extends AsyncNotifier<List<ExpenseLog>> {
  @override
  Future<List<ExpenseLog>> build() async {
    return DatabaseService.instance.getAllExpenceLogs();
  }

  Future<void> _refresh() async {
    state = await AsyncValue.guard(
      () => DatabaseService.instance.getAllExpenceLogs(),
    );
  }

  Future<bool> addExpenceLog(ExpenseLog log) async {
    final success = await DatabaseService.instance.addExpenceLog(log);
    if (success) {
      await _refresh();
      ref.invalidate(accountsProvider); // balance changed — dashboard needs to refetch
    }
    return success;
  }

  Future<bool> updateExpenceLog(ExpenseLog log) async {
    final success = await DatabaseService.instance.updateExpenceLog(log);
    if (success) {
      await _refresh();
      ref.invalidate(accountsProvider);
    }
    return success;
  }

  Future<bool> deleteExpenceLog(int id) async {
    final success = await DatabaseService.instance.deleteExpenceLog(id);
    if (success) {
      await _refresh();
      ref.invalidate(accountsProvider);
    }
    return success;
  }
}

final expenseLogsProvider =
    AsyncNotifierProvider<ExpenseLogsNotifier, List<ExpenseLog>>(
  ExpenseLogsNotifier.new,
);