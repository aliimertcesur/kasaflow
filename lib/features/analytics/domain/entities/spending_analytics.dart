import 'package:flutter/foundation.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

@immutable
class CategorySpending {
  const CategorySpending({
    required this.category,
    required this.amountInCents,
    required this.percentage,
  });

  final TransactionCategory category;
  final int amountInCents;
  final double percentage;

  double get amount => amountInCents / 100;
}

@immutable
class SpendingAnalytics {
  const SpendingAnalytics({
    required this.totalIncomeInCents,
    required this.totalExpenseInCents,
    required this.categoryBreakdown,
    required this.spentByCategoryInCents,
  });

  factory SpendingAnalytics.fromTransactions(
    List<FinanceTransaction> transactions,
  ) {
    var totalIncome = 0;
    var totalExpense = 0;
    final categoryTotals = <TransactionCategory, int>{};

    for (final tx in transactions) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amountInCents;
      } else {
        totalExpense += tx.amountInCents;
        categoryTotals.update(
          tx.category,
          (current) => current + tx.amountInCents,
          ifAbsent: () => tx.amountInCents,
        );
      }
    }

    final breakdown = categoryTotals.entries.map((entry) {
      return CategorySpending(
        category: entry.key,
        amountInCents: entry.value,
        percentage: _percentage(entry.value, totalExpense),
      );
    }).toList()..sort((a, b) => b.amountInCents.compareTo(a.amountInCents));

    return SpendingAnalytics(
      totalIncomeInCents: totalIncome,
      totalExpenseInCents: totalExpense,
      categoryBreakdown: List<CategorySpending>.unmodifiable(breakdown),
      spentByCategoryInCents: Map<TransactionCategory, int>.unmodifiable(
        categoryTotals,
      ),
    );
  }

  final int totalIncomeInCents;
  final int totalExpenseInCents;
  final List<CategorySpending> categoryBreakdown;
  final Map<TransactionCategory, int> spentByCategoryInCents;

  int get netBalanceInCents => totalIncomeInCents - totalExpenseInCents;

  double get savingsRatePercentage {
    if (totalIncomeInCents <= 0) return 0;
    final saved = totalIncomeInCents - totalExpenseInCents;
    if (saved <= 0) return 0;
    return (saved * 100) / totalIncomeInCents;
  }

  static double _percentage(int part, int total) {
    if (total <= 0) return 0;
    return (part * 100) / total;
  }
}
