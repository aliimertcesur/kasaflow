import 'dart:async';

import 'package:kasaflow/core/database/platform_repositories.dart';
import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/budgets/domain/repositories/budget_repository.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

PlatformRepositories createPlatformRepositories(
  void Function(void Function()) onDispose,
) {
  final transactions = _InMemoryWebTransactionRepository();
  final budgets = _InMemoryWebBudgetRepository();
  onDispose(() {
    transactions.dispose();
    budgets.dispose();
  });
  return PlatformRepositories(transactions: transactions, budgets: budgets);
}

class _InMemoryWebTransactionRepository implements TransactionRepository {
  final List<FinanceTransaction> _items = [];
  final StreamController<List<FinanceTransaction>> _controller =
      StreamController<List<FinanceTransaction>>.broadcast();
  int _nextId = 1;

  Stream<List<FinanceTransaction>> _stream() async* {
    yield List<FinanceTransaction>.unmodifiable(_items);
    yield* _controller.stream;
  }

  void _emit() {
    _controller.add(List<FinanceTransaction>.unmodifiable(_items));
  }

  @override
  Stream<List<FinanceTransaction>> watchAllTransactions() => _stream();

  @override
  Stream<List<FinanceTransaction>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    return _stream().map(
      (items) => items
          .where(
            (item) =>
                item.occurredAt.year == year && item.occurredAt.month == month,
          )
          .toList(),
    );
  }

  @override
  Future<int> addTransaction(FinanceTransaction transaction) async {
    final id = _nextId++;
    _items.insert(0, transaction.copyWith(id: id));
    _emit();
    return id;
  }

  @override
  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final index = _items.indexWhere((item) => item.id == transaction.id);
    if (index != -1) {
      _items[index] = transaction;
      _emit();
    }
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _items.removeWhere((item) => item.id == id);
    _emit();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}

class _InMemoryWebBudgetRepository implements BudgetRepository {
  final Map<TransactionCategory, CategoryBudget> _items = {};
  final StreamController<List<CategoryBudget>> _controller =
      StreamController<List<CategoryBudget>>.broadcast();
  int _nextId = 1;

  List<CategoryBudget> _sorted() {
    final list = _items.values.toList()
      ..sort((a, b) => a.category.name.compareTo(b.category.name));
    return List<CategoryBudget>.unmodifiable(list);
  }

  Stream<List<CategoryBudget>> _stream() async* {
    yield _sorted();
    yield* _controller.stream;
  }

  void _emit() {
    _controller.add(_sorted());
  }

  @override
  Stream<List<CategoryBudget>> watchAllBudgets() => _stream();

  @override
  Future<void> upsertBudget({
    required TransactionCategory category,
    required int monthlyLimitInCents,
  }) async {
    final existing = _items[category];
    _items[category] = CategoryBudget(
      id: existing?.id ?? _nextId++,
      category: category,
      monthlyLimitInCents: monthlyLimitInCents,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  @override
  Future<void> deleteBudget(TransactionCategory category) async {
    _items.remove(category);
    _emit();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
