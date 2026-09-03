import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/model/accouont.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/dashboard_stats_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class AnalyticsBox extends ConsumerStatefulWidget {
  const AnalyticsBox({super.key});

  @override
  ConsumerState<AnalyticsBox> createState() => _AnalyticsBoxState();
}

class _AnalyticsBoxState extends ConsumerState<AnalyticsBox> {
  int? _selectedAccountId; // null = All
  StatsPeriod _selectedPeriod = StatsPeriod.day;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accountsAsync = ref.watch(accountsProvider);
    final statsAsync = ref.watch(
      dashboardStatsProvider(
        DashboardStatsParams(accountId: _selectedAccountId, period: _selectedPeriod),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Account filter
          accountsAsync.when(
            loading: () => const SizedBox(height: 32),
            error: (e, _) => const SizedBox(height: 32),
            data: (accounts) => SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _selectedAccountId == null,
                    onTap: () => setState(() => _selectedAccountId = null),
                  ),
                  for (final a in accounts) ...[
                    const Gap(8),
                    _FilterChip(
                      label: a.name,
                      selected: _selectedAccountId == a.id,
                      onTap: () => setState(() => _selectedAccountId = a.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Gap(12),

          // Period toggle
          _PeriodToggle(
            selected: _selectedPeriod,
            onChanged: (p) => setState(() => _selectedPeriod = p),
          ),
          const Gap(16),

          statsAsync.when(
            loading: () => const SizedBox(
              height: 140,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SizedBox(
              height: 140,
              child: Center(child: Text('Failed to load stats: $e')),
            ),
            data: (stats) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Spent / Earned
                Row(
                  children: [
                    Expanded(
                      child: _AmountBlock(
                        label: 'Spent',
                        amount: stats.totalSpent,
                        color: AppColors.debit,
                        textTheme: textTheme,
                      ),
                    ),
                    Container(width: 1, height: 36, color: Colors.grey.shade300),
                    const Gap(14),
                    Expanded(
                      child: _AmountBlock(
                        label: 'Earned',
                        amount: stats.totalEarned,
                        color: AppColors.credit,
                        textTheme: textTheme,
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                const Divider(height: 1),
                const Gap(16),

                // Top 3 categories
                Text(
                  'Top Categories',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(10),
                if (stats.topCategories.isEmpty)
                  Text(
                    'No category spend yet',
                    style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                  )
                else
                  ...stats.topCategories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _CategoryBar(category: c, textTheme: textTheme),
                    ),
                  ),
                const Gap(8),
                const Divider(height: 1),
                const Gap(12),

                // Transaction counts
                Row(
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 16, color: AppColors.textSecondary),
                    const Gap(6),
                    Text(
                      '${stats.transactionCountToday} today',
                      style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                    ),
                    const Gap(14),
                    Icon(Icons.date_range_outlined, size: 16, color: AppColors.textSecondary),
                    const Gap(6),
                    Text(
                      '${stats.transactionCountWeek} this week',
                      style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          // border: Border.all(
          //   color: selected ? AppColors.secondary : Colors.grey.shade300,
          // ),
        ),
        child: Center(
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: selected ? AppColors.textWhite : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onChanged;

  const _PeriodToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: StatsPeriod.values.map((p) {
          final isSelected = p == selected;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(p),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondary.withOpacity(0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    p.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AmountBlock extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final TextTheme textTheme;

  const _AmountBlock({
    required this.label,
    required this.amount,
    required this.color,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary)),
        const Gap(2),
        Text(
          '₹${amount.toStringAsFixed(0)}',
          style: textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800,fontSize: 20),
        ),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final CategoryPercent category;
  final TextTheme textTheme;

  const _CategoryBar({required this.category, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                category.categoryName,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${category.percent.toStringAsFixed(0)}% · ₹${category.amount.toStringAsFixed(0)}',
              style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const Gap(4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (category.percent / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}