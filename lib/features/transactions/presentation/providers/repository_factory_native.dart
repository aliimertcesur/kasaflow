import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/transactions/data/repositories/drift_transaction_repository.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

TransactionRepository createPlatformTransactionRepository(
  void Function(void Function()) onDispose,
) {
  final db = AppDatabase();
  onDispose(db.close);
  return DriftTransactionRepository(db);
}
