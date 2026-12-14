import 'package:flutter_test/flutter_test.dart';
import 'package:kasaflow/core/utils/csv_exporter.dart';
import 'package:kasaflow/features/analytics/domain/entities/spending_analytics.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

void main() {
  group('SpendingAnalytics & CsvExporter', () {
    test('computes totals, savings rate, and sorted breakdown', () {
      final transactions = [
        FinanceTransaction(
          id: 1,
          title: 'Salary',
          amountInCents: 1000000,
          type: TransactionType.income,
          category: TransactionCategory.salary,
          occurredAt: DateTime(2026, 12, 14),
        ),
        FinanceTransaction(
          id: 2,
          title: 'Rent',
          amountInCents: 450000,
          type: TransactionType.expense,
          category: TransactionCategory.housing,
          occurredAt: DateTime(2026, 12, 14),
        ),
        FinanceTransaction(
          id: 3,
          title: 'Groceries',
          amountInCents: 150000,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          occurredAt: DateTime(2026, 12, 14),
        ),
      ];

      final analytics = SpendingAnalytics.fromTransactions(transactions);

      expect(analytics.totalIncomeInCents, 1000000);
      expect(analytics.totalExpenseInCents, 600000);
      expect(analytics.netBalanceInCents, 400000);
      expect(analytics.savingsRatePercentage, 40);
      expect(analytics.categoryBreakdown, hasLength(2));
      expect(
        analytics.categoryBreakdown.first.category,
        TransactionCategory.housing,
      );
      expect(analytics.categoryBreakdown.first.percentage, 75);
      expect(analytics.categoryBreakdown.last.percentage, 25);
    });

    test('handles empty transactions safely', () {
      final analytics = SpendingAnalytics.fromTransactions(const []);

      expect(analytics.netBalanceInCents, 0);
      expect(analytics.savingsRatePercentage, 0);
      expect(analytics.categoryBreakdown, isEmpty);
    });

    test('exports RFC-4180 escaped CSV rows', () {
      final csv = CsvExporter.transactionsToCsv([
        FinanceTransaction(
          id: 7,
          title: 'Lunch, Cafe',
          amountInCents: 25050,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          occurredAt: DateTime(2026, 12, 14),
          note: 'Team "sync" meal',
        ),
      ]);

      expect(csv, contains('ID,Title,Type,Category,Amount,Date,Note'));
      expect(csv, contains('"Lunch, Cafe"'));
      expect(csv, contains('"Team ""sync"" meal"'));
      expect(csv, contains('250.50'));
    });
  });
}
