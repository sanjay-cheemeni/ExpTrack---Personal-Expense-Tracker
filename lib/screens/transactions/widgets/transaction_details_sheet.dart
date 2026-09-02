import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/category.dart';
import 'package:expence_tracker/model/enums/transaction_type.dart';
import 'package:expence_tracker/model/expence_log.dart';
import 'package:expence_tracker/model/label.dart';
import 'package:expence_tracker/model/user.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

Future<void> showTransactionDetailsSheet(
  BuildContext context, {
  required ExpenseLog log,
  required Account? account,
  required Category? category,
  required User? user,
  required List<Label> labels,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => TransactionDetailsSheet(
      log: log,
      account: account,
      category: category,
      user: user,
      labels: labels,
    ),
  );
}

class TransactionDetailsSheet extends StatelessWidget {
  final ExpenseLog log;
  final Account? account;
  final Category? category;
  final User? user;
  final List<Label> labels;

  const TransactionDetailsSheet({
    super.key,
    required this.log,
    required this.account,
    required this.category,
    required this.user,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final debit = isDebitType(log.transactionType);
    final amountColor = debit ? Colors.red.shade400 : Colors.green.shade600;

    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
            const Gap(20),

            Center(
              child: Text(
                '${debit ? '-' : '+'} ₹${log.amount.toStringAsFixed(2)}',
                style: textTheme.headlineMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Gap(4),
            Center(
              child: Text(
                log.transactionType.name,
                style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
              ),
            ),
            const Gap(24),

            _DetailRow(
              icon: Icons.category_outlined,
              label: 'Category',
              value: category?.name ?? 'Uncategorized',
              valueColor: category?.color,
            ),
            _DetailRow(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Account',
              value: account?.name ?? '—',
            ),
            if (user != null)
              _DetailRow(
                icon: Icons.person_outline,
                label: 'Person',
                value: user!.name,
              ),
            if (log.dueDate != null)
              _DetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Due Date',
                value: '${log.dueDate!.day}/${log.dueDate!.month}/${log.dueDate!.year}',
              ),
            if (user != null)
              _DetailRow(
                icon: log.isSettled ? Icons.check_circle_outline : Icons.pending_outlined,
                label: 'Status',
                value: log.isSettled ? 'Settled' : 'Pending',
                valueColor: log.isSettled ? Colors.green.shade600 : Colors.orange.shade700,
              ),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Created',
              value:
                  '${log.createdAt.day}/${log.createdAt.month}/${log.createdAt.year}',
            ),

            if (labels.isNotEmpty) ...[
              const Gap(8),
              Text(
                'Labels',
                style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const Gap(8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: labels
                    .map((l) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(l.name, style: textTheme.labelSmall),
                        ))
                    .toList(),
              ),
            ],

            if (log.notes != null && log.notes!.trim().isNotEmpty) ...[
              const Gap(16),
              Text(
                'Notes',
                style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const Gap(6),
              Text(log.notes!, style: textTheme.bodyMedium),
            ],
            const Gap(8),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const Gap(10),
          Text(label, style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}