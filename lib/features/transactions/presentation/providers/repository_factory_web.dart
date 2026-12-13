import 'dart:async';

import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';
import 'package:kasaflow/features/transactions/domain/repositories/transaction_repository.dart';

TransactionRepository createPlatformTransactionRepository(
  void Function(void Function()) onDispose,
) {
  final repository = _InMemoryWebTransactionRepository();
  onDispose(repository.dispose);
  return repository;
}

class _InMemoryWebTransactionRepository implements TransactionRepository {
  final List<FinanceTransaction> _items = [];
  final StreamController<List<FinanceTransaction>> _controller =
      StreamController<List<FinanceTransaction>>.broadcast();
  int _nextId = 1;

  Stream<List<FinanceTransaction>> _stream() async* {
    yield List<FinanceTransaction>.unmodifiable(_items);
    yield* _controller.stream;
  }

  void _emit() {
    _controller.add(List<FinanceTransaction>.unmodifiable(_items));
  }

  @override
  Stream<List<FinanceTransaction>> watchAllTransactions() => _stream();

  @override
  Stream<List<FinanceTransaction>> watchTransactionsByMonth({
    required int year,
    required int month,
  }) {
    return _stream().map(
      (items) => items
          .where(
            (item) =>
                item.occurredAt.year == year && item.occurredAt.month == month,
          )
          .toList(),
    );
  }

  @override
  Future<int> addTransaction(FinanceTransaction transaction) async {
    final id = _nextId++;
    _items.insert(0, transaction.copyWith(id: id));
    _emit();
    return id;
  }

  @override
  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final index = _items.indexWhere((item) => item.id == transaction.id);
    if (index != -1) {
      _items[index] = transaction;
      _emit();
    }
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _items.removeWhere((item) => item.id == id);
    _emit();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
