import 'package:expence_tracker/model/expence_log.dart';
import 'package:expence_tracker/provider/categories_provider.dart';
import 'package:expence_tracker/provider/expense_logs_provider.dart';
import 'package:expence_tracker/provider/labels_provider.dart';
import 'package:expence_tracker/provider/users_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionFilters {
  final String search;
  final Set<int> categoryIds;
  final Set<int> labelIds;
  final int? userId;
  final int? accountId; // NEW

  const TransactionFilters({
    this.search = '',
    this.categoryIds = const {},
    this.labelIds = const {},
    this.userId,
    this.accountId, // NEW
  });

  bool get isEmpty =>
      search.trim().isEmpty &&
      categoryIds.isEmpty &&
      labelIds.isEmpty &&
      userId == null &&
      accountId == null; // NEW

  TransactionFilters copyWith({
    String? search,
    Set<int>? categoryIds,
    Set<int>? labelIds,
    int? userId,
    bool clearUser = false,
    int? accountId, // NEW
    bool clearAccount = false, // NEW
  }) {
    return TransactionFilters(
      search: search ?? this.search,
      categoryIds: categoryIds ?? this.categoryIds,
      labelIds: labelIds ?? this.labelIds,
      userId: clearUser ? null : (userId ?? this.userId),
      accountId: clearAccount ? null : (accountId ?? this.accountId), // NEW
    );
  }
}

class TransactionFiltersNotifier extends Notifier<TransactionFilters> {
  @override
  TransactionFilters build() => const TransactionFilters();

  void setSearch(String value) => state = state.copyWith(search: value);

  void toggleCategory(int id) {
    final updated = {...state.categoryIds};
    updated.contains(id) ? updated.remove(id) : updated.add(id);
    state = state.copyWith(categoryIds: updated);
  }

  void toggleLabel(int id) {
    final updated = {...state.labelIds};
    updated.contains(id) ? updated.remove(id) : updated.add(id);
    state = state.copyWith(labelIds: updated);
  }

  void setUser(int? id) => state = state.copyWith(userId: id, clearUser: id == null);

  // NEW
  void setAccount(int? id) =>
      state = state.copyWith(accountId: id, clearAccount: id == null);

  void clear() => state = const TransactionFilters();
}

final transactionFiltersProvider =
    NotifierProvider<TransactionFiltersNotifier, TransactionFilters>(
  TransactionFiltersNotifier.new,
);

final filteredExpenseLogsProvider = Provider<AsyncValue<List<ExpenseLog>>>((ref) {
  final logsAsync = ref.watch(expenseLogsProvider);
  final filters = ref.watch(transactionFiltersProvider);
  final categoriesAsync = ref.watch(categoriesProvider);
  final labelsAsync = ref.watch(labelsProvider);
  final usersAsync = ref.watch(usersProvider);

  return logsAsync.whenData((logs) {
    final categoryNameById = <int, String>{
      for (final c in categoriesAsync.value ?? const [])
        if (c.id != null) c.id!: c.name,
    };
    final labelNameById = <int, String>{
      for (final l in labelsAsync.value ?? const [])
        if (l.id != null) l.id!: l.name,
    };
    final userNameById = <int, String>{
      for (final u in usersAsync.value ?? const [])
        if (u.id != null) u.id!: u.name,
    };

    final query = filters.search.trim().toLowerCase();

    return logs.where((log) {
      if (query.isNotEmpty) {
        final notes = (log.notes ?? '').toLowerCase();
        final categoryName = (categoryNameById[log.categoryId] ?? '').toLowerCase();
        final userName =
            log.userId != null ? (userNameById[log.userId] ?? '').toLowerCase() : '';
        final labelNames =
            log.labelIds.map((id) => (labelNameById[id] ?? '').toLowerCase()).join(' ');

        final matches = notes.contains(query) ||
            categoryName.contains(query) ||
            userName.contains(query) ||
            labelNames.contains(query);

        if (!matches) return false;
      }

      if (filters.categoryIds.isNotEmpty && !filters.categoryIds.contains(log.categoryId)) {
        return false;
      }
      if (filters.labelIds.isNotEmpty && !log.labelIds.any(filters.labelIds.contains)) {
        return false;
      }
      if (filters.userId != null && log.userId != filters.userId) {
        return false;
      }
      // NEW
      if (filters.accountId != null && log.accountId != filters.accountId) {
        return false;
      }
      return true;
    }).toList();
  });
});