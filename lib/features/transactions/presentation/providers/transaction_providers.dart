import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftTransactionRepository(db);
});

final allTransactionsProvider = StreamProvider<List<FinanceTransaction>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchAllTransactions();
});
