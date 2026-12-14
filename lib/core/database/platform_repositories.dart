import 'package:kasaflow/features/budgets/domain/repositories/budget_repository.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

class PlatformRepositories {
  const PlatformRepositories({
    required this.transactions,
    required this.budgets,
  });

  final TransactionRepository transactions;
  final BudgetRepository budgets;
}
