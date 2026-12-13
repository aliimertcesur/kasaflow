import 'package:drift/drift.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

@DataClassName('BudgetEntry')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get category => textEnum<TransactionCategory>().unique()();

  IntColumn get monthlyLimitInCents => integer()();

  DateTimeColumn get updatedAt => dateTime()();
}
