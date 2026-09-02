import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/category.dart';
import 'package:expence_tracker/model/label.dart';
import 'package:expence_tracker/model/user.dart';
import 'package:expence_tracker/provider/transaction_filter_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

Future<void> showTransactionFilterSheet(
  BuildContext context, {
  required List<Account> accounts, // NEW
  required List<Category> categories,
  required List<Label> labels,
  required List<User> users,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => TransactionFilterSheet(
      accounts: accounts, // NEW
      categories: categories,
      labels: labels,
      users: users,
    ),
  );
}

class TransactionFilterSheet extends ConsumerWidget {
  final List<Account> accounts; // NEW
  final List<Category> categories;
  final List<Label> labels;
  final List<User> users;

  const TransactionFilterSheet({
    super.key,
    required this.accounts, // NEW
    required this.categories,
    required this.labels,
    required this.users,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final filters = ref.watch(transactionFiltersProvider);
    final notifier = ref.read(transactionFiltersProvider.notifier);

    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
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
              Row(
                children: [
                  Text('Filters', style: textTheme.bodyLarge),
                  const Spacer(),
                  if (!filters.isEmpty)
                    TextButton(onPressed: notifier.clear, child: const Text('Clear all')),
                ],
              ),
              const Gap(16),

              // NEW — Account
              if (accounts.isNotEmpty) ...[
                Text('Account',
                    style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: accounts.map((a) {
                    final selected = filters.accountId == a.id;
                    return FilterChip(
                      label: Text(a.name),
                      selected: selected,
                      onSelected: (_) => notifier.setAccount(selected ? null : a.id),
                      showCheckmark: false,
                      selectedColor: AppColors.secondary.withOpacity(0.15),
                      backgroundColor: AppColors.primaryBackground,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected ? AppColors.secondary : AppColors.textPrimary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.secondary : Colors.grey.shade200,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    );
                  }).toList(),
                ),
                const Gap(20),
              ],

              if (categories.isNotEmpty) ...[
                Text('Category',
                    style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((c) {
                    final selected = filters.categoryIds.contains(c.id);
                    return FilterChip(
                      label: Text(c.name),
                      selected: selected,
                      onSelected: (_) => notifier.toggleCategory(c.id!),
                      showCheckmark: false,
                      selectedColor: (c.color ?? AppColors.secondary).withOpacity(0.15),
                      backgroundColor: AppColors.primaryBackground,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected ? (c.color ?? AppColors.secondary) : AppColors.textPrimary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? (c.color ?? AppColors.secondary) : Colors.grey.shade200,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    );
                  }).toList(),
                ),
                const Gap(20),
              ],

              if (labels.isNotEmpty) ...[
                Text('Labels',
                    style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: labels.map((l) {
                    final selected = filters.labelIds.contains(l.id);
                    return FilterChip(
                      label: Text(l.name),
                      selected: selected,
                      onSelected: (_) => notifier.toggleLabel(l.id!),
                      showCheckmark: false,
                      selectedColor: AppColors.secondary.withOpacity(0.15),
                      backgroundColor: AppColors.primaryBackground,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected ? AppColors.secondary : AppColors.textPrimary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.secondary : Colors.grey.shade200,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    );
                  }).toList(),
                ),
                const Gap(20),
              ],

              if (users.isNotEmpty) ...[
                Text('Person',
                    style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: users.map((u) {
                    final selected = filters.userId == u.id;
                    return FilterChip(
                      label: Text(u.name),
                      selected: selected,
                      onSelected: (_) => notifier.setUser(selected ? null : u.id),
                      showCheckmark: false,
                      selectedColor: AppColors.secondary.withOpacity(0.15),
                      backgroundColor: AppColors.primaryBackground,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: selected ? AppColors.secondary : AppColors.textPrimary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.secondary : Colors.grey.shade200,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    );
                  }).toList(),
                ),
                const Gap(20),
              ],

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}