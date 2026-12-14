import 'package:kasaflow/features/transactions/domain/entities/finance_transaction.dart';

abstract final class CsvExporter {
  static const String _header = 'ID,Title,Type,Category,Amount,Date,Note';

  static String transactionsToCsv(List<FinanceTransaction> transactions) {
    final buffer = StringBuffer()..writeln(_header);

    for (final tx in transactions) {
      final row = [
        '${tx.id ?? ''}',
        _escape(tx.title),
        tx.type.name,
        tx.category.name,
        tx.amount.toStringAsFixed(2),
        tx.occurredAt.toIso8601String(),
        _escape(tx.note ?? ''),
      ].join(',');
      buffer.writeln(row);
    }

    return buffer.toString();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      final escaped = value.replaceAll('"', '""');
      return '"$escaped"';
    }
    return value;
  }
}
