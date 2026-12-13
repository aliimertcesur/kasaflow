import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:kasaflow/features/transactions/presentation/providers/repository_factory_native.dart'
    if (dart.library.js_interop) 'package:kasaflow/features/transactions/presentation/providers/repository_factory_web.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return createPlatformTransactionRepository(ref.onDispose);
});

final allTransactionsProvider = StreamProvider<List<FinanceTransaction>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchAllTransactions();
});
