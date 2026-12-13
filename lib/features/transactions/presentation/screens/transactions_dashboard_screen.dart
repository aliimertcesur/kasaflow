import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/utils/formatters.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';
import 'package:kasaflow/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:kasaflow/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:kasaflow/features/transactions/presentation/widgets/balance_summary_card.dart';

class TransactionsDashboardScreen extends ConsumerWidget {
  const TransactionsDashboardScreen({super.key});

  Future<void> _openAddSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(allTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('KasaFlow'), centerTitle: false),
      body: transactionsAsync.when(
        data: (transactions) => Column(
          children: [
            BalanceSummaryCard(transactions: transactions),
            Expanded(
              child: transactions.isEmpty
                  ? const _EmptyTransactionsView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      itemCount: transactions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = transactions[index];
                        return _TransactionTile(transaction: item);
                      },
                    ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Failed to load transactions: $error')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('open_add_transaction_fab'),
        onPressed: () => unawaited(_openAddSheet(context)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Transaction'),
      ),
    );
  }
}

class _EmptyTransactionsView extends StatelessWidget {
  const _EmptyTransactionsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'No transactions yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Add Transaction" to record your first income or expense.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.transaction});

  final FinanceTransaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.type == TransactionType.income;
    final amountPrefix = isIncome ? '+' : '-';
    final amountColor = isIncome ? Colors.green.shade700 : Colors.red.shade700;
    final id = transaction.id;

    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIncome
              ? Colors.green.withValues(alpha: 0.12)
              : Colors.red.withValues(alpha: 0.12),
          child: Icon(
            isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
            color: amountColor,
          ),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${transaction.category.name.toUpperCase()} • '
          '${AppFormatters.shortDate(transaction.occurredAt)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$amountPrefix'
              '${AppFormatters.currencyFromCents(transaction.amountInCents)}',
              style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
            ),
            if (id != null)
              IconButton(
                tooltip: 'Delete transaction',
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () => unawaited(
                  ref.read(transactionRepositoryProvider).deleteTransaction(id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
