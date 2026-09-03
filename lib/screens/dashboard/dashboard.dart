import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/accouont.dart';
import 'package:ExpTrack/model/enums/account_type.dart';
import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/model/expence_log.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/analytics_provider.dart';
import 'package:ExpTrack/provider/expense_logs_provider.dart';
import 'package:ExpTrack/screens/dashboard/widgets/account_tile.dart';
import 'package:ExpTrack/screens/dashboard/widgets/analytics_box.dart';
import 'package:ExpTrack/screens/settings/account_settings.dart';
import 'package:ExpTrack/screens/transactions/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

class DashBoardPage extends ConsumerWidget {
  const DashBoardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    final accountsAsync = ref.watch(accountsProvider);
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            const Gap(55),

            // Header
            Row(
              children: [
                Icon(Icons.balance, color: const Color(0xFF0E37BD)),
                Gap(10),
                Text('ExpTrack', style: textTheme.bodyLarge),
              ],
            ),
            const Gap(4),
            Text('personal expense tracker.', style: textTheme.labelMedium),

            const Gap(20),

            // Accounts
            Text('Accounts', style: textTheme.bodyMedium),
            const Gap(8),

            AccountsBox(accountsAsync: accountsAsync, textTheme: textTheme),
            const Gap(20),

            // Analytics
            Text('Analytics', style: textTheme.bodyMedium),
            const Gap(8),

            AnalyticsBox(),

            const Gap(20),

            // Recent Transactions
            Text('Recent Transactions', style: textTheme.bodyMedium),
            const Gap(8),

            RecentTransactionBox(),

            const Gap(20),
          ],
        ),
      ),
    );
  }
}

class RecentTransactionBox extends ConsumerWidget {
  const RecentTransactionBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    AsyncValue expenseLogAsync = ref.watch(expenseLogsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    return SizedBox(
      width: double.infinity,

      // height: 250,
      child: expenseLogAsync.when(
        data: (transactions) {
          final accounts = <int, Account>{
            for (final a in accountsAsync.value ?? <Account>[])
              if (a.id != null) a.id!: a,
          };
          return RecentTransactionsList(
            accounts: accounts,
            textTheme: textTheme,
            transactions: transactions,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class RecentTransactionsList extends StatelessWidget {
  const RecentTransactionsList({
    super.key,
    required this.accounts,
    required this.textTheme,
    required this.transactions,
  });

  final Map<int, Account> accounts;
  final TextTheme textTheme;
  final List<ExpenseLog> transactions;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return _EmptyState(textTheme: textTheme);
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: transactions.length > 4 ? 4 : transactions.length,
      separatorBuilder: (_, __) => const Gap(10),
      itemBuilder: (context, i) {
        final transaction = transactions[i];
        final account = accounts[transaction.accountId]?.name ?? 'Unknown';
        final amount = transaction.amount;
        final isDebit = transaction.transactionType == TransactionType.debit;
        final time = _formatDateTime(transaction.createdAt);

        return _TransactionTile(
          account: account,
          time: time,
          amount: amount,
          isDebit: isDebit,
          textTheme: textTheme,
        );
      },
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.account,
    required this.time,
    required this.amount,
    required this.isDebit,
    required this.textTheme,
  });

  final String account;
  final String time;
  final double amount;
  final bool isDebit;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isDebit ? AppColors.debit : AppColors.credit;

    return Material(
      color: AppColors.primaryBackground,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // navigate to transaction details
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              // Icon avatar
              // Container(
              //   width: 40,
              //   height: 40,
              //   decoration: BoxDecoration(
              //     color: accentColor.withOpacity(0.12),
              //     shape: BoxShape.circle,
              //   ),
              //   child: Icon(
              //     isDebit
              //         ? Icons.arrow_upward_rounded
              //         : Icons.arrow_downward_rounded,
              //     color: accentColor,
              //     size: 20,
              //   ),
              // ),
              const Gap(12),

              // Account + time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      account,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      time,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Gap(8),

              // Amount
              Text(
                '${isDebit ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const Gap(8),
          Text(
            'No recent transactions',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(dt.year, dt.month, dt.day);

  final difference = today.difference(date).inDays;

  final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';

  final time = '$hour:$minute $period';

  if (difference == 0) {
    return 'Today · $time';
  } else if (difference == 1) {
    return 'Yesterday · $time';
  } else if (difference >= 2 && difference <= 7) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return '${weekdays[dt.weekday - 1]} · $time';
  } else {
    return '${dt.day}/${dt.month}/${dt.year} · $time';
  }
}

class AccountsBox extends StatelessWidget {
  const AccountsBox({
    super.key,
    required this.accountsAsync,
    required this.textTheme,
  });

  final AsyncValue<List<Account>> accountsAsync;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: 120,
      child: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return AddAccountBox(
              textTheme: textTheme,
              message: 'No Accounts yet',
            );
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: accounts.length > 1
                ? accounts.length
                : accounts.length + 1,
            itemBuilder: (context, index) {
              if (index == accounts.length) {
                return AddAccountBox(
                  textTheme: textTheme,
                  message: 'Add more account',
                );
              }

              final account = accounts[index];

              return AccountItem(
                name: account.name,
                balance: account.balance,
                last_balance: account.lastBalance,
                type: account.accountType,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            'Failed to load accounts',
            style: textTheme.labelMedium?.copyWith(color: Colors.red),
          ),
        ),
      ),
    );
  }
}

class AddAccountBox extends StatelessWidget {
  const AddAccountBox({
    super.key,
    required this.textTheme,
    required this.message,
  });

  final TextTheme textTheme;
  final String message;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: screenWidth * 0.6,
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => AccountsSettings()),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Manage Accounts',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(2),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 10,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
