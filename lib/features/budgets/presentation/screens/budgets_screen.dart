import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/utils/formatters.dart';
import 'package:kasaflow/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/budgets/presentation/providers/budget_providers.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

const List<TransactionCategory> _expenseCategories = [
  TransactionCategory.food,
  TransactionCategory.housing,
  TransactionCategory.transport,
  TransactionCategory.bills,
  TransactionCategory.shopping,
  TransactionCategory.health,
  TransactionCategory.entertainment,
  TransactionCategory.other,
];

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _openSetBudgetSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _SetBudgetSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(allBudgetsProvider);
    final analyticsAsync = ref.watch(spendingAnalyticsProvider);
    final spentMap =
        analyticsAsync.whenOrNull(
          data: (analytics) => analytics.spentByCategoryInCents,
        ) ??
        const <TransactionCategory, int>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budgets'), centerTitle: false),
      body: budgetsAsync.when(
        data: (budgets) {
          if (budgets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.track_changes_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No category budgets set',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Set monthly spending caps to track category thresholds.',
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

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: budgets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final budget = budgets[index];
              final spent = spentMap[budget.category] ?? 0;
              return _BudgetProgressCard(budget: budget, spentInCents: spent);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_openSetBudgetSheet(context)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Set Budget'),
      ),
    );
  }
}

class _BudgetProgressCard extends ConsumerWidget {
  const _BudgetProgressCard({required this.budget, required this.spentInCents});

  final CategoryBudget budget;
  final int spentInCents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratio = budget.ratioForSpent(spentInCents);
    final clamped = ratio.clamp(0, 1).toDouble();
    final isOver = budget.isOverLimit(spentInCents);
    final isWarning = !isOver && ratio >= 0.8;

    final barColor = isOver
        ? Colors.red.shade600
        : isWarning
        ? Colors.amber.shade700
        : Colors.teal.shade500;

    final percentageLabel = '${(ratio * 100).toStringAsFixed(0)}%';
    final categoryName = budget.category.name.toUpperCase();

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    categoryName,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  isOver ? 'OVER LIMIT ($percentageLabel)' : percentageLabel,
                  style: TextStyle(
                    color: barColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  tooltip: 'Remove budget',
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  onPressed: () => unawaited(
                    ref
                        .read(budgetRepositoryProvider)
                        .deleteBudget(budget.category),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: clamped,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: barColor,
            ),
            const SizedBox(height: 10),
            Text(
              '${AppFormatters.currencyFromCents(spentInCents)} spent of '
              '${AppFormatters.currencyFromCents(budget.monthlyLimitInCents)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SetBudgetSheet extends ConsumerStatefulWidget {
  const _SetBudgetSheet();

  @override
  ConsumerState<_SetBudgetSheet> createState() => _SetBudgetSheetState();
}

class _SetBudgetSheetState extends ConsumerState<_SetBudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  TransactionCategory _selectedCategory = TransactionCategory.food;
  bool _isSaving = false;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _isSaving) return;

    final parsed = double.tryParse(
      _limitController.text.trim().replaceAll(',', '.'),
    );
    if (parsed == null || parsed <= 0) return;

    setState(() => _isSaving = true);
    final navigator = Navigator.of(context);

    await ref
        .read(budgetRepositoryProvider)
        .upsertBudget(
          category: _selectedCategory,
          monthlyLimitInCents: (parsed * 100).round(),
        );

    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Set Category Budget',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _expenseCategories.map((category) {
                  final name = category.name;
                  final label = '${name[0].toUpperCase()}${name.substring(1)}';
                  return ChoiceChip(
                    label: Text(label),
                    selected: _selectedCategory == category,
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limitController,
                decoration: const InputDecoration(
                  labelText: 'Monthly Limit (₺)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a monthly limit';
                  }
                  final parsed = double.tryParse(
                    value.trim().replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _isSaving ? null : () => unawaited(_save()),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
