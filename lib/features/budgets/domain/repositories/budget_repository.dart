import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

abstract interface class BudgetRepository {
  Stream<List<CategoryBudget>> watchAllBudgets();

  Future<void> upsertBudget({
    required TransactionCategory category,
    required int monthlyLimitInCents,
  });

  Future<void> deleteBudget(TransactionCategory category);
}
