import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/database/platform_repositories_provider.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return ref.watch(platformRepositoriesProvider).transactions;
});

final allTransactionsProvider = StreamProvider<List<FinanceTransaction>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchAllTransactions();
});
