import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/budgets/domain/repositories/budget_repository.dart';
import 'package:kasaflow/features/budgets/presentation/providers/budget_providers.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:kasaflow/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:kasaflow/main.dart';

class _FakeTransactionRepository implements TransactionRepository {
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
  }) => _stream();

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

  Future<void> dispose() => _controller.close();
}

class _FakeBudgetRepository implements BudgetRepository {
  final Map<TransactionCategory, CategoryBudget> _items = {};
  final StreamController<List<CategoryBudget>> _controller =
      StreamController<List<CategoryBudget>>.broadcast();

  Stream<List<CategoryBudget>> _stream() async* {
    yield _items.values.toList();
    yield* _controller.stream;
  }

  void _emit() => _controller.add(_items.values.toList());

  @override
  Stream<List<CategoryBudget>> watchAllBudgets() => _stream();

  @override
  Future<void> upsertBudget({
    required TransactionCategory category,
    required int monthlyLimitInCents,
  }) async {
    _items[category] = CategoryBudget(
      id: 1,
      category: category,
      monthlyLimitInCents: monthlyLimitInCents,
      updatedAt: DateTime(2026, 12, 14),
    );
    _emit();
  }

  @override
  Future<void> deleteBudget(TransactionCategory category) async {
    _items.remove(category);
    _emit();
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  testWidgets('renders empty state and adds a new transaction', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 1200)
      ..devicePixelRatio = 1;
    addTearDown(() {
      tester.view
        ..resetPhysicalSize()
        ..resetDevicePixelRatio();
    });

    final fakeTxRepo = _FakeTransactionRepository();
    final fakeBudgetRepo = _FakeBudgetRepository();
    addTearDown(fakeTxRepo.dispose);
    addTearDown(fakeBudgetRepo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(fakeTxRepo),
          budgetRepositoryProvider.overrideWithValue(fakeBudgetRepo),
        ],
        child: const KasaFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KasaFlow'), findsOneWidget);
    expect(find.text('No transactions yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open_add_transaction_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('transaction_title_field')),
      'Morning Coffee',
    );
    await tester.enterText(
      find.byKey(const Key('transaction_amount_field')),
      '125.50',
    );

    final saveButton = find.byKey(const Key('save_transaction_button'));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Morning Coffee'), findsOneWidget);
    expect(find.text('No transactions yet'), findsNothing);
  });

  testWidgets('loads sample data and navigates across Budgets and Analytics', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1200)
      ..devicePixelRatio = 1;
    addTearDown(() {
      tester.view
        ..resetPhysicalSize()
        ..resetDevicePixelRatio();
    });

    final fakeTxRepo = _FakeTransactionRepository();
    final fakeBudgetRepo = _FakeBudgetRepository();
    addTearDown(fakeTxRepo.dispose);
    addTearDown(fakeBudgetRepo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(fakeTxRepo),
          budgetRepositoryProvider.overrideWithValue(fakeBudgetRepo),
        ],
        child: const KasaFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('load_sample_data_button')));
    await tester.pumpAndSettle();

    expect(find.text('Monthly Salary'), findsOneWidget);

    await tester.tap(find.text('Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Budgets'), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Spending Analytics'), findsOneWidget);
    expect(find.text('Savings Rate'), findsOneWidget);
  });
}
