import 'package:drift/drift.dart';
import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/budgets/domain/repositories/budget_repository.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

class DriftBudgetRepository implements BudgetRepository {
  const DriftBudgetRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<CategoryBudget>> watchAllBudgets() {
    final query = _db.select(_db.budgets)
      ..orderBy([(table) => OrderingTerm.asc(table.category)]);

    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsertBudget({
    required TransactionCategory category,
    required int monthlyLimitInCents,
  }) async {
    final now = DateTime.now();
    await _db
        .into(_db.budgets)
        .insert(
          BudgetsCompanion.insert(
            category: category,
            monthlyLimitInCents: monthlyLimitInCents,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => BudgetsCompanion(
              monthlyLimitInCents: Value(monthlyLimitInCents),
              updatedAt: Value(now),
            ),
            target: [_db.budgets.category],
          ),
        );
  }

  @override
  Future<void> deleteBudget(TransactionCategory category) async {
    await (_db.delete(
      _db.budgets,
    )..where((table) => table.category.equals(category.name))).go();
  }

  static CategoryBudget _toDomain(BudgetEntry row) {
    return CategoryBudget(
      id: row.id,
      category: row.category,
      monthlyLimitInCents: row.monthlyLimitInCents,
      updatedAt: row.updatedAt,
    );
  }
}
