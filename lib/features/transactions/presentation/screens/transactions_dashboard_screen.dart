import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/utils/csv_exporter.dart';
import 'package:kasaflow/core/utils/formatters.dart';
import 'package:kasaflow/features/budgets/presentation/providers/budget_providers.dart';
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

  Future<void> _copyCsv(BuildContext context, String csv) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await Clipboard.setData(ClipboardData(text: csv));
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('CSV copied to clipboard')),
    );
  }

  Future<void> _openCsvDialog(
    BuildContext context,
    List<FinanceTransaction> transactions,
  ) async {
    final csv = CsvExporter.transactionsToCsv(transactions);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Export Transactions (CSV)'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: SelectableText(
                csv,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () => unawaited(_copyCsv(dialogContext, csv)),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy CSV'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(allTransactionsProvider);
    final currentItems = transactionsAsync.whenOrNull(data: (items) => items);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KasaFlow'),
        centerTitle: false,
        actions: [
          if (currentItems != null && currentItems.isNotEmpty)
            IconButton(
              tooltip: 'Export CSV',
              icon: const Icon(Icons.download_rounded),
              onPressed: () => unawaited(_openCsvDialog(context, currentItems)),
            ),
        ],
      ),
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

class _EmptyTransactionsView extends ConsumerWidget {
  const _EmptyTransactionsView();

  Future<void> _seedSampleData(WidgetRef ref) async {
    final txRepo = ref.read(transactionRepositoryProvider);
    final budgetRepo = ref.read(budgetRepositoryProvider);
    final now = DateTime.now();

    await txRepo.addTransaction(
      FinanceTransaction(
        title: 'Monthly Salary',
        amountInCents: 8500000,
        type: TransactionType.income,
        category: TransactionCategory.salary,
        occurredAt: now,
      ),
    );
    await txRepo.addTransaction(
      FinanceTransaction(
        title: 'Apartment Rent',
        amountInCents: 2200000,
        type: TransactionType.expense,
        category: TransactionCategory.housing,
        occurredAt: now,
      ),
    );
    await txRepo.addTransaction(
      FinanceTransaction(
        title: 'Weekly Groceries',
        amountInCents: 425050,
        type: TransactionType.expense,
        category: TransactionCategory.food,
        occurredAt: now,
      ),
    );
    await txRepo.addTransaction(
      FinanceTransaction(
        title: 'City Transit Pass',
        amountInCents: 145000,
        type: TransactionType.expense,
        category: TransactionCategory.transport,
        occurredAt: now,
      ),
    );

    await budgetRepo.upsertBudget(
      category: TransactionCategory.housing,
      monthlyLimitInCents: 2500000,
    );
    await budgetRepo.upsertBudget(
      category: TransactionCategory.food,
      monthlyLimitInCents: 600000,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: SingleChildScrollView(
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
                'Tap "Add Transaction" or load sample data to explore charts.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('load_sample_data_button'),
                onPressed: () => unawaited(_seedSampleData(ref)),
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Load Sample Data'),
              ),
            ],
          ),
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
