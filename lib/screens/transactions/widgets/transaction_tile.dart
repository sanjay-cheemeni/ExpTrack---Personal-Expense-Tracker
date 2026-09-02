import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/category.dart';
import 'package:expence_tracker/model/enums/transaction_type.dart';
import 'package:expence_tracker/model/expence_log.dart';
import 'package:expence_tracker/model/user.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class TransactionTile extends StatelessWidget {
  final ExpenseLog log;
  final Account? account;
  final Category? category;
  final User? user;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.log,
    required this.account,
    required this.category,
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final debit = isDebitType(log.transactionType);
    final amountColor = debit ? Colors.red.shade400 : Colors.green.shade600;
    final categoryColor = category?.color ?? AppColors.secondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Direction icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: amountColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                debit ? Icons.arrow_downward : Icons.arrow_upward,
                color: amountColor,
                size: 18,
              ),
            ),
            const Gap(12),

            // Category + created date/time + account/person
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: categoryColor, shape: BoxShape.circle),
                      ),
                      const Gap(6),
                      Expanded(
                        child: Text(
                          category?.name ?? 'Uncategorized',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Gap(3),
                  Text(
                    _formatDateTime(log.createdAt),
                    style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                  ),
                  const Gap(4),
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet_outlined,
                          size: 12, color: AppColors.textSecondary),
                      const Gap(4),
                      Flexible(
                        child: Text(
                          account?.name ?? '—',
                          style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (user != null) ...[
                        const Gap(10),
                        Icon(Icons.person, size: 12, color: AppColors.secondary),
                        const Gap(4),
                        Flexible(
                          child: Text(
                            user!.name,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Gap(8),

            // Amount
            Text(
              '${debit ? '-' : '+'} ₹${log.amount.toStringAsFixed(2)}',
              style: textTheme.bodyMedium?.copyWith(
                color: amountColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year} · $hour:$minute $period';
  }
}