import 'package:drift/drift.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

@DataClassName('TransactionEntry')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text().withLength(min: 1, max: 120)();

  IntColumn get amountInCents => integer()();

  TextColumn get type => textEnum<TransactionType>()();

  TextColumn get category => textEnum<TransactionCategory>()();

  DateTimeColumn get occurredAt => dateTime()();

  TextColumn get note => text().nullable()();
}
