import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/enums/account_type.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

Future<Account?> showAccountPickerSheet(
  BuildContext context, {
  required List<Account> accounts,
  required Account? selected,
}) {
  return showModalBottomSheet<Account>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AccountPickerSheet(accounts: accounts, selected: selected),
  );
}

class AccountPickerSheet extends StatelessWidget {
  final List<Account> accounts;
  final Account? selected;

  const AccountPickerSheet({super.key, required this.accounts, required this.selected});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Gap(16),
            Text('Select Account', style: textTheme.bodyLarge),
            const Gap(12),
            ListView.separated(
              shrinkWrap: true,
              itemCount: accounts.length,
              separatorBuilder: (_, __) => const Gap(8),
              itemBuilder: (context, index) {
                final account = accounts[index];
                final isSelected = account.id == selected?.id;

                return InkWell(
                  onTap: () => Navigator.pop(context, account),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.secondary.withOpacity(0.1)
                          : AppColors.primaryBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.secondary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            account.accountType == AccountType.inBank
                                ? Icons.account_balance
                                : Icons.wallet,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                account.name,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                account.accountType == AccountType.inBank
                                    ? 'Bank Account'
                                    : 'Wallet',
                                style: textTheme.labelSmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${account.balance.toStringAsFixed(2)}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isSelected) ...[
                          const Gap(8),
                          Icon(Icons.check_circle, color: AppColors.secondary, size: 20),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const Gap(12),
          ],
        ),
      ),
    );
  }
}