import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/utils/formatters.dart';
import 'package:kasaflow/features/analytics/domain/entities/spending_analytics.dart';
import 'package:kasaflow/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(spendingAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Analytics'),
        centerTitle: false,
      ),
      body: analyticsAsync.when(
        data: (analytics) => _AnalyticsBody(analytics: analytics),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({required this.analytics});

  final SpendingAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final savingsRatio =
        analytics.savingsRatePercentage.clamp(0, 100).toDouble() / 100;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Savings Rate',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  '${analytics.savingsRatePercentage.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: savingsRatio,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (analytics.categoryBreakdown.isEmpty)
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.donut_large_rounded,
                    size: 52,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No expense data yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add expense transactions to see your category breakdown.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expense Breakdown',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 48,
                        sections: analytics.categoryBreakdown.map((item) {
                          return PieChartSectionData(
                            value: item.amount,
                            title: '${item.percentage.toStringAsFixed(0)}%',
                            color: _categoryColor(item.category),
                            radius: 56,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...analytics.categoryBreakdown.map((item) {
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: _categoryColor(item.category),
                ),
                title: Text(
                  item.category.name.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${item.percentage.toStringAsFixed(1)}% of expenses',
                ),
                trailing: Text(
                  AppFormatters.currencyFromCents(item.amountInCents),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  static Color _categoryColor(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.housing => const Color(0xFF0D9488),
      TransactionCategory.food => const Color(0xFFF59E0B),
      TransactionCategory.transport => const Color(0xFF3B82F6),
      TransactionCategory.bills => const Color(0xFF8B5CF6),
      TransactionCategory.shopping => const Color(0xFFEC4899),
      TransactionCategory.health => const Color(0xFF10B981),
      TransactionCategory.entertainment => const Color(0xFFF97316),
      _ => const Color(0xFF64748B),
    };
  }
}
