import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/database/platform_repositories_provider.dart';
import 'package:kasaflow/features/budgets/domain/entities/category_budget.dart';
import 'package:kasaflow/features/budgets/domain/repositories/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return ref.watch(platformRepositoriesProvider).budgets;
});

final allBudgetsProvider = StreamProvider<List<CategoryBudget>>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return repository.watchAllBudgets();
});
