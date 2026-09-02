import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/category.dart';
import 'package:expence_tracker/model/user.dart';
import 'package:expence_tracker/provider/accounts_provider.dart';
import 'package:expence_tracker/provider/categories_provider.dart';
import 'package:expence_tracker/provider/expense_logs_provider.dart';
import 'package:expence_tracker/provider/labels_provider.dart';
import 'package:expence_tracker/provider/transaction_filter_provider.dart';
import 'package:expence_tracker/provider/users_provider.dart';
import 'package:expence_tracker/screens/transactions/widgets/transaction_details_sheet.dart';
import 'package:expence_tracker/screens/transactions/widgets/transaction_filter_sheet.dart';
import 'package:expence_tracker/screens/transactions/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(expenseLogsProvider);
    await ref.read(expenseLogsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filters = ref.watch(transactionFiltersProvider);
    final logsAsync = ref.watch(filteredExpenseLogsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final labelsAsync = ref.watch(labelsProvider);
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('Transactions', style: textTheme.bodyLarge),
        actions: [
          IconButton(
            icon: Icon(
              filters.isEmpty ? Icons.filter_list : Icons.filter_alt,
              color: filters.isEmpty ? Colors.black : AppColors.secondary,
            ),
            onPressed: () => showTransactionFilterSheet(
              context,
              accounts: accountsAsync.value ?? [], // NEW
              categories: categoriesAsync.value ?? [],
              labels: labelsAsync.value ?? [],
              users: usersAsync.value ?? [],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) =>
                  ref.read(transactionFiltersProvider.notifier).setSearch(v),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: AppColors.primaryBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (logs) {
                if (logs.isEmpty) {
                  return const Center(child: Text('No transactions found'));
                }

                final accounts = <int, Account>{
                  for (final a in accountsAsync.value ?? <Account>[])
                    if (a.id != null) a.id!: a,
                };
                final categories = <int, Category>{
                  for (final c in categoriesAsync.value ?? <Category>[])
                    if (c.id != null) c.id!: c,
                };
                final users = <int, User>{
                  for (final u in usersAsync.value ?? <User>[])
                    if (u.id != null) u.id!: u,
                };
                final allLabels = labelsAsync.value ?? [];

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: logs.length,
                    separatorBuilder: (_, __) => const Gap(8),
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final account = accounts[log.accountId];
                      final category = categories[log.categoryId];
                      final user = log.userId != null
                          ? users[log.userId]
                          : null;

                      return TransactionTile(
                        log: log,
                        account: account,
                        category: category,
                        user: user,
                        onTap: () => showTransactionDetailsSheet(
                          context,
                          log: log,
                          account: account,
                          category: category,
                          user: user,
                          labels: allLabels
                              .where((l) => log.labelIds.contains(l.id))
                              .toList(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
