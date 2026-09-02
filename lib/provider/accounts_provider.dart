import 'package:expence_tracker/services/database_service/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expence_tracker/model/accouont.dart';

class AccountsNotifier extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() async {
    return DatabaseService.instance.getAllAccounts();
  }

  Future<void> _refresh() async {
    state = await AsyncValue.guard(
      () => DatabaseService.instance.getAllAccounts(),
    );
  }

  /// Returns true on success.
  Future<bool> addAccount(Account account) async {
    final success = await DatabaseService.instance.addAccount(account);
    if (success) await _refresh();
    return success;
  }

  /// Requires account.id to be non-null.
  Future<bool> editAccount(Account account) async {
    final success = await DatabaseService.instance.updateAccount(account);
    if (success) await _refresh();
    return success;
  }

  Future<bool> deleteAccount(int id) async {
    final success = await DatabaseService.instance.deleteAccount(id);
    if (success) await _refresh();
    return success;
  }
}

final accountsProvider =
    AsyncNotifierProvider<AccountsNotifier, List<Account>>(
  AccountsNotifier.new,
);