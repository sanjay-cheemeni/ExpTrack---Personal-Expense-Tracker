import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/enums/account_type.dart';
import 'package:expence_tracker/provider/accounts_provider.dart';
import 'package:expence_tracker/screens/dashboard/widgets/account_tile.dart';
import 'package:expence_tracker/screens/settings/account_settings.dart';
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
                Icon(Icons.balance, color: AppColors.primary),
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

            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.primaryBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Analytics')),
            ),

            const Gap(20),

            // Recent Transactions
            Text('Recent Transactions', style: textTheme.bodyMedium),
            const Gap(8),

            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.primaryBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Recent Transactions')),
            ),

            const Gap(20),
          ],
        ),
      ),
    );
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
