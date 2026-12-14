import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/budgets/data/repositories/drift_budget_repository.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

void main() {
  late AppDatabase database;
  late DriftBudgetRepository repository;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftBudgetRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftBudgetRepository', () {
    test('inserts and watches category budgets', () async {
      await repository.upsertBudget(
        category: TransactionCategory.food,
        monthlyLimitInCents: 1500000,
      );

      final budgets = await repository.watchAllBudgets().first;

      expect(budgets, hasLength(1));
      expect(budgets.single.category, TransactionCategory.food);
      expect(budgets.single.monthlyLimit, 15000);
    });

    test('upserts existing category budget without duplicating row', () async {
      await repository.upsertBudget(
        category: TransactionCategory.transport,
        monthlyLimitInCents: 300000,
      );
      await repository.upsertBudget(
        category: TransactionCategory.transport,
        monthlyLimitInCents: 450000,
      );

      final budgets = await repository.watchAllBudgets().first;

      expect(budgets, hasLength(1));
      expect(budgets.single.monthlyLimitInCents, 450000);
    });

    test('deletes budget by category', () async {
      await repository.upsertBudget(
        category: TransactionCategory.shopping,
        monthlyLimitInCents: 500000,
      );

      await repository.deleteBudget(TransactionCategory.shopping);

      final budgets = await repository.watchAllBudgets().first;
      expect(budgets, isEmpty);
    });
  });
}
