import 'package:drift/drift.dart';
import 'package:kasaflow/core/database/app_database.dart';
import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

class DriftTransactionRepository implements TransactionRepository {
  const DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<FinanceTransaction>> watchAllTransactions() {
    final query = _db.select(_db.transactions)
      ..orderBy([
        (table) => OrderingTerm.desc(table.occurredAt),
        (table) => OrderingTerm.desc(table.id),
      ]);

    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<FinanceTransaction>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    final startOfMonth = DateTime(year, month);
    final startOfNextMonth = DateTime(year, month + 1);

    final query = _db.select(_db.transactions)
      ..where(
        (table) =>
            table.occurredAt.isBiggerOrEqualValue(startOfMonth) &
            table.occurredAt.isSmallerThanValue(startOfNextMonth),
      )
      ..orderBy([
        (table) => OrderingTerm.desc(table.occurredAt),
        (table) => OrderingTerm.desc(table.id),
      ]);

    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<int> addTransaction(FinanceTransaction transaction) {
    return _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            title: transaction.title,
            amountInCents: transaction.amountInCents,
            type: transaction.type,
            category: transaction.category,
            occurredAt: transaction.occurredAt,
            note: Value(transaction.note),
          ),
        );
  }

  @override
  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final id = transaction.id;
    if (id == null) {
      throw ArgumentError('Cannot update a transaction without an id.');
    }

    await (_db.update(
      _db.transactions,
    )..where((table) => table.id.equals(id))).write(
      TransactionsCompanion(
        title: Value(transaction.title),
        amountInCents: Value(transaction.amountInCents),
        type: Value(transaction.type),
        category: Value(transaction.category),
        occurredAt: Value(transaction.occurredAt),
        note: Value(transaction.note),
      ),
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await (_db.delete(
      _db.transactions,
    )..where((table) => table.id.equals(id))).go();
  }

  static FinanceTransaction _toDomain(TransactionEntry row) {
    return FinanceTransaction(
      id: row.id,
      title: row.title,
      amountInCents: row.amountInCents,
      type: row.type,
      category: row.category,
      occurredAt: row.occurredAt,
      note: row.note,
    );
  }
}
