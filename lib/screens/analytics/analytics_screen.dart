import 'package:ExpTrack/core/theme/app_colors.dart';
import 'package:ExpTrack/core/theme/chart_colors.dart';
import 'package:ExpTrack/provider/accounts_provider.dart';
import 'package:ExpTrack/provider/analytics_chart_provider.dart';
import 'package:ExpTrack/provider/analytics_provider.dart';
import 'package:ExpTrack/provider/balance_trend_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int? _selectedAccountId; // null = All, applies to bar/line/highest-lowest

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accountsAsync = ref.watch(accountsProvider);
    final chartsAsync = ref.watch(chartsDataProvider(_selectedAccountId));
    final summaryAsync = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text('Analytics', style: textTheme.bodyLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Account filter — applies to bar/line/highest-lowest blocks below
          accountsAsync.when(
            loading: () => const SizedBox(height: 32),
            error: (e, _) => const SizedBox(height: 32),
            data: (accounts) => SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _Chip(
                    label: 'All',
                    selected: _selectedAccountId == null,
                    onTap: () => setState(() => _selectedAccountId = null),
                  ),
                  for (final a in accounts) ...[
                    const Gap(8),
                    _Chip(
                      label: a.name,
                      selected: _selectedAccountId == a.id,
                      onTap: () => setState(() => _selectedAccountId = a.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Gap(20),

          chartsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(child: Text('Failed to load: $e')),
            ),
            data: (charts) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balance trend — reuses the page's existing account filter
                _SectionTitle('Balance Trend', textTheme),
                BalanceTrendFlow(
                  selectedAccountId: _selectedAccountId,
                  textTheme: textTheme,
                ),
                const Gap(24),

                // Line — trend (last 30 days, respects filter)
                // _SectionTitle('Spend Trend (30 days)', textTheme),
                // _LineBlock(points: charts.last30DaysLine, textTheme: textTheme),
                // const Gap(24),

                // Bar — day by day (last 14 days, respects filter)
                _SectionTitle('Daily Spend', textTheme),
                _BarBlock(bars: charts.last14DaysBar, textTheme: textTheme),
                const Gap(24),

                // Pie — account-wise (always all accounts)
                _SectionTitle('Account wise spend', textTheme),
                _PieBlock(
                  slices: charts.accountWiseSpend,
                  textTheme: textTheme,
                ),
                const Gap(24),

                // Pie — category-wise (respects filter)
                _SectionTitle('Category wise spend', textTheme),
                _PieBlock(
                  slices: charts.categoryWiseSpend,
                  textTheme: textTheme,
                ),
                const Gap(24),

                // Highest / Lowest
                _SectionTitle('Highest & Lowest Spend', textTheme),
                _HighLowBlock(charts: charts, textTheme: textTheme),
                const Gap(24),
              ],
            ),
          ),

          // Time pattern + Person + Insights — from analyticsProvider
          summaryAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
            data: (summary) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Spending Pattern', textTheme),
                _WeekdayPatternBlock(summary: summary, textTheme: textTheme),
                const Gap(24),

                if (summary.personBreakdown.isNotEmpty) ...[
                  _SectionTitle('People', textTheme),
                  _PersonBlock(summary: summary, textTheme: textTheme),
                  const Gap(24),
                ],

                if (summary.insights.isNotEmpty) ...[
                  _SectionTitle('Smart Insights', textTheme),
                  _InsightsBlock(
                    insights: summary.insights,
                    textTheme: textTheme,
                  ),
                  const Gap(24),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BalanceTrendFlow extends StatelessWidget {
  const BalanceTrendFlow({
    super.key,
    required this._selectedAccountId,
    required this.textTheme,
  });

  final int? _selectedAccountId;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final trendAsync = ref.watch(balanceTrendProvider(_selectedAccountId));
        return trendAsync.when(
          loading: () => const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) =>
              SizedBox(height: 220, child: Center(child: Text('Error: $e'))),
          data: (points) =>
              _BalanceTrendBlock(points: points, textTheme: textTheme),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final TextTheme textTheme;
  const _SectionTitle(this.text, this.textTheme);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(20),
          // border: Border.all(color: selected ? AppColors.primary : Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: selected ? AppColors.textWhite : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

// ---- Pie chart block, reused for account-wise and category-wise ----
class _PieBlock extends StatelessWidget {
  final List<SlicePercent> slices;
  final TextTheme textTheme;
  const _PieBlock({required this.slices, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) return _EmptyBox(textTheme: textTheme);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: slices.map((s) {
                  return PieChartSectionData(
                    value: s.amount,
                    title: '${s.percent.toStringAsFixed(0)}%',
                    color: colorForSeed(s.colorSeed),
                    radius: 55,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Gap(12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: slices.map((s) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colorForSeed(s.colorSeed),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Gap(6),
                  Text(
                    '${s.label} · ₹${s.amount.toStringAsFixed(0)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ---- Bar chart block (day by day) ----
class _BarBlock extends StatefulWidget {
  final List<DayBar> bars;
  final TextTheme textTheme;
  const _BarBlock({required this.bars, required this.textTheme});

  @override
  State<_BarBlock> createState() => _BarBlockState();
}

class _BarBlockState extends State<_BarBlock> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    final textTheme = widget.textTheme;

    if (bars.isEmpty || bars.every((b) => b.amount == 0)) {
      return _EmptyBox(textTheme: textTheme);
    }
    final maxY =
        bars.map((b) => b.amount).reduce((a, b) => a > b ? a : b) * 1.6;
    final resolvedMaxY = maxY == 0 ? 10 : maxY;

    // Minimum visible height for zero-value bars, relative to the chart scale.
    final stubHeight = resolvedMaxY * 0.015;

    // Width allocated per bar (bar + gap). Tweak to taste.
    const double barSlotWidth = 70;
    final chartWidth = bars.length * barSlotWidth;

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: SizedBox(
          width: chartWidth < MediaQuery.of(context).size.width
              ? MediaQuery.of(context).size.width - 40
              : chartWidth,
          child: BarChart(
            BarChartData(
              maxY: resolvedMaxY.toDouble(),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              groupsSpace: 20,
              barTouchData: BarTouchData(
                enabled: false,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (group) => Colors.transparent,
                  tooltipPadding: EdgeInsets.zero,
                  tooltipMargin: 0,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final actual = bars[groupIndex].amount;
                    return BarTooltipItem(
                      _formatAmount(actual),
                      textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 9,
                          ) ??
                          const TextStyle(fontSize: 9),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= bars.length) {
                        return const SizedBox.shrink();
                      }
                      final d = bars[i].date;
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _formatDateTime(d),
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 8,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: bars.asMap().entries.map((e) {
                final isZero = e.value.amount == 0;
                return BarChartGroupData(
                  barsSpace: 1,
                  x: e.key,
                  showingTooltipIndicators: [0],
                  barRods: [
                    BarChartRodData(
                      toY: isZero ? stubHeight : e.value.amount,
                      color: isZero
                          ? AppColors.primary.withOpacity(0.25)
                          : AppColors.primary,
                      width: 20,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  String _formatAmount(double value) {
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}k';
    }
    return value.toStringAsFixed(0);
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();

    final date = DateTime(dt.year, dt.month, dt.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return 'Today';
    }

    if (date == yesterday) {
      return 'Yesterday';
    }

    final difference = today.difference(date).inDays;

    if (difference > 1 && difference < 7) {
      const weekdays = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];

      return weekdays[date.weekday - 1];
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]}';
  }
}

// ---- Line chart block (30-day trend) ----
class _LineBlock extends StatelessWidget {
  final List<DayBar> points;
  final TextTheme textTheme;
  const _LineBlock({required this.points, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty || points.every((p) => p.amount == 0)) {
      return _EmptyBox(textTheme: textTheme);
    }

    final amounts = points.map((p) => p.amount).toList();
    final rawMax = amounts.reduce((a, b) => a > b ? a : b);
    final rawMin = amounts.reduce((a, b) => a < b ? a : b);
    final range = rawMax - rawMin;

    // Padding proportional to range, with a sane fallback when range is 0.
    final padding = range == 0
        ? (rawMax.abs() * 0.2).clamp(1, double.infinity)
        : range * 0.15;

    final maxY = rawMax + padding;
    final minY = (rawMin - padding).clamp(double.negativeInfinity, rawMin);

    // Interval for y-axis labels (roughly 4-5 grid lines).
    final span = maxY - minY;
    final interval = span <= 0 ? 1.0 : span / 4;

    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LineChart(
        LineChartData(
          maxY: maxY == 0 ? 10 : maxY,
          minY: minY,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => AppColors.primary,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final index = spot.x.toInt();
                  final label = (index >= 0 && index < points.length)
                      ? _formatDateTime(points[index].date)
                      : '';
                  return LineTooltipItem(
                    '${_formatAmount(spot.y)}\n$label',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: points
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.amount))
                  .toList(),
              isCurved: true,
              color: AppColors.primary,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double value) {
    if (value.abs() >= 1000) {
      return '₹ ${(value / 1000).toStringAsFixed(1)}k';
    }
    return '₹ ' + value.toStringAsFixed(0);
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
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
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

      return '${weekdays[dt.weekday - 1]}';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }
}

// ---- Highest / Lowest block ----
class _HighLowBlock extends StatelessWidget {
  final ChartsData charts;
  final TextTheme textTheme;
  const _HighLowBlock({required this.charts, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Highest',
            amount: charts.highestSpend,
            date: charts.highestSpendDate,
            color: AppColors.debit,
            textTheme: textTheme,
          ),
        ),
        const Gap(12),
        Expanded(
          child: _StatTile(
            label: 'Lowest',
            amount: charts.lowestSpend,
            date: charts.lowestSpendDate,
            color: AppColors.credit,
            textTheme: textTheme,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final double amount;
  final DateTime? date;
  final Color color;
  final TextTheme textTheme;

  const _StatTile({
    required this.label,
    required this.amount,
    required this.date,
    required this.color,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Gap(4),
          Text(
            '₹${amount.toStringAsFixed(0)}',
            style: textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (date != null)
            Text(
              '${date!.day}/${date!.month}/${date!.year}',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

// ---- Weekday pattern block ----
class _WeekdayPatternBlock extends StatelessWidget {
  final dynamic summary; // AnalyticsSummary
  final TextTheme textTheme;
  const _WeekdayPatternBlock({required this.summary, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    final weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final List spending = summary.spendingByWeekday;
    if (spending.isEmpty) return _EmptyBox(textTheme: textTheme);

    final maxAmount = spending
        .map((w) => w.amount as double)
        .reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: spending.map<Widget>((w) {
          final ratio = maxAmount > 0 ? (w.amount / maxAmount) : 0.0;
          final isHighest = summary.highestSpendingWeekday == w.weekday;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 70 * ratio + 4,
                decoration: BoxDecoration(
                  color: isHighest
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const Gap(6),
              Text(
                weekdayNames[w.weekday - 1],
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ---- Person block ----
class _PersonBlock extends StatelessWidget {
  final dynamic summary;
  final TextTheme textTheme;
  const _PersonBlock({required this.summary, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    final List people = summary.personBreakdown;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: people.map<Widget>((p) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    p.userName,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (p.pendingAmount > 0)
                  Text(
                    '₹${p.pendingAmount.toStringAsFixed(0)} pending',
                    style: textTheme.labelSmall?.copyWith(
                      color: Colors.orange.shade700,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---- Insights block ----
class _InsightsBlock extends StatelessWidget {
  final List<String> insights;
  final TextTheme textTheme;
  const _InsightsBlock({required this.insights, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: insights.map((text) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 16,
                  color: AppColors.primary,
                ),
                const Gap(8),
                Expanded(child: Text(text, style: textTheme.labelMedium)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final TextTheme textTheme;
  const _EmptyBox({required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'No data yet',
        style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

class _BalanceTrendBlock extends StatelessWidget {
  final List<BalancePoint> points;
  final TextTheme textTheme;
  const _BalanceTrendBlock({required this.points, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return _EmptyBox(textTheme: textTheme);

    final balances = points.map((p) => p.balance).toList();
    final minY = balances.reduce((a, b) => a < b ? a : b);
    final maxY = balances.reduce((a, b) => a > b ? a : b);
    final padding = ((maxY - minY).abs() * 0.15).clamp(10, double.infinity);

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      // padding: EdgeInsets.symmetric(vertical: 8, horizontal: 1),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              'Balance: ₹${points.last.balance.toStringAsFixed(0)}',
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: minY - padding,
                maxY: maxY + padding,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (s) {
                      final point = points[s.x.toInt()];
                      final sign = point.delta >= 0
                          ? AppColors.credit
                          : AppColors.debit;

                      return sign;
                    },

                    getTooltipItems: (spots) => spots.map((s) {
                      final point = points[s.x.toInt()];
                      final sign = point.delta >= 0 ? '+' : '-';
                      return LineTooltipItem(
                        '₹${point.balance.toStringAsFixed(0)}\n₹${point.delta.toStringAsFixed(0)}',

                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: points
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.balance))
                        .toList(),
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: AppColors.primary,
                    barWidth: 03,

                    dotData: FlDotData(
                      show: false,
                      // show:
                      //     points.length <=
                      //     20, // avoid dot clutter with many transactions
                      // getDotPainter: (spot, percent, bar, index) {
                      //   final delta = points[index].delta;
                      //   return FlDotCirclePainter(
                      //     radius: 3,
                      //     color: delta >= 0
                      //         ? AppColors.credit
                      //         : AppColors.debit,
                      //     strokeWidth: 0,
                      //   );
                      // },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.primary.withOpacity(0.3),

                          AppColors.primary.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
