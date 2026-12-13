import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';

abstract interface class TransactionRepository {
  Stream<List<FinanceTransaction>> watchAllTransactions();

  Stream<List<FinanceTransaction>> watchTransactionsByMonth({
    required int year,
    required int month,
  });

  Future<int> addTransaction(FinanceTransaction transaction);

  Future<void> updateTransaction(FinanceTransaction transaction);

  Future<void> deleteTransaction(int id);
}
