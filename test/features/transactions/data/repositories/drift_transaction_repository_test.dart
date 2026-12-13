import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

void main() {
  late AppDatabase database;
  late DriftTransactionRepository repository;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftTransactionRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftTransactionRepository', () {
    test(
      'adds transactions and watches them ordered by newest first',
      () async {
        final olderExpense = FinanceTransaction(
          title: 'Groceries',
          amountInCents: 45050,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          occurredAt: DateTime(2026, 12, 10),
          note: 'Weekly market',
        );
        final newerIncome = FinanceTransaction(
          title: 'Monthly Salary',
          amountInCents: 8500000,
          type: TransactionType.income,
          category: TransactionCategory.salary,
          occurredAt: DateTime(2026, 12, 12),
        );

        await repository.addTransaction(olderExpense);
        await repository.addTransaction(newerIncome);

        final items = await repository.watchAllTransactions().first;

        expect(items, hasLength(2));
        expect(items.first.title, 'Monthly Salary');
        expect(items.first.amount, 85000);
        expect(items.last.title, 'Groceries');
        expect(items.last.amount, 450.5);
        expect(items.last.note, 'Weekly market');
      },
    );

    test('updates an existing transaction', () async {
      final insertedId = await repository.addTransaction(
        FinanceTransaction(
          title: 'Coffee',
          amountInCents: 12000,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          occurredAt: DateTime(2026, 12, 13),
        ),
      );

      await repository.updateTransaction(
        FinanceTransaction(
          id: insertedId,
          title: 'Coffee & Pastry',
          amountInCents: 19500,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          occurredAt: DateTime(2026, 12, 13),
          note: 'With colleague',
        ),
      );

      final items = await repository.watchAllTransactions().first;

      expect(items, hasLength(1));
      expect(items.single.title, 'Coffee & Pastry');
      expect(items.single.amountInCents, 19500);
      expect(items.single.note, 'With colleague');
    });

    test('deletes a transaction by id', () async {
      final insertedId = await repository.addTransaction(
        FinanceTransaction(
          title: 'Cinema Ticket',
          amountInCents: 25000,
          type: TransactionType.expense,
          category: TransactionCategory.entertainment,
          occurredAt: DateTime(2026, 12, 13),
        ),
      );

      await repository.deleteTransaction(insertedId);

      final items = await repository.watchAllTransactions().first;
      expect(items, isEmpty);
    });

    test('filters transactions strictly within the requested month', () async {
      await repository.addTransaction(
        FinanceTransaction(
          title: 'November Bill',
          amountInCents: 60000,
          type: TransactionType.expense,
          category: TransactionCategory.bills,
          occurredAt: DateTime(2026, 11, 28),
        ),
      );
      await repository.addTransaction(
        FinanceTransaction(
          title: 'December Rent',
          amountInCents: 2200000,
          type: TransactionType.expense,
          category: TransactionCategory.housing,
          occurredAt: DateTime(2026, 12, 5),
        ),
      );

      final decemberItems = await repository
          .watchTransactionsByMonth(year: 2026, month: 12)
          .first;

      expect(decemberItems, hasLength(1));
      expect(decemberItems.single.title, 'December Rent');
    });
  });
}
