import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/core/database/platform_repositories.dart';
import 'package:kasaflow/features/budgets/data/repositories/drift_budget_repository.dart';
import 'package:kasaflow/features/transactions/data/repositories/drift_transaction_repository.dart';

PlatformRepositories createPlatformRepositories(
  void Function(void Function()) onDispose,
) {
  final db = AppDatabase();
  onDispose(db.close);
  return PlatformRepositories(
    transactions: DriftTransactionRepository(db),
    budgets: DriftBudgetRepository(db),
  );
}
