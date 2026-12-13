import 'package:flutter/material.dart';
import 'package:kasaflow/core/utils/formatters.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({required this.transactions, super.key});

  final List<FinanceTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    var totalIncomeCents = 0;
    var totalExpenseCents = 0;

    for (final item in transactions) {
      if (item.type == TransactionType.income) {
        totalIncomeCents += item.amountInCents;
      } else {
        totalExpenseCents += item.amountInCents;
      }
    }

    final netBalanceCents = totalIncomeCents - totalExpenseCents;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Net Balance',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 6),
            Text(
              AppFormatters.currencyFromCents(netBalanceCents),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Income',
                    amountText: AppFormatters.currencyFromCents(
                      totalIncomeCents,
                    ),
                    icon: Icons.arrow_downward_rounded,
                    iconColor: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    label: 'Expenses',
                    amountText: AppFormatters.currencyFromCents(
                      totalExpenseCents,
                    ),
                    icon: Icons.arrow_upward_rounded,
                    iconColor: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.amountText,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String amountText;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final surfaceColor = Theme.of(context).colorScheme.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelSmall),
                  Text(
                    amountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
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
