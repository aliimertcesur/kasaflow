import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/features/analytics/domain/entities/spending_analytics.dart';
import 'package:kasaflow/features/transactions/presentation/providers/transaction_providers.dart';

final spendingAnalyticsProvider = Provider<AsyncValue<SpendingAnalytics>>((
  ref,
) {
  return ref
      .watch(allTransactionsProvider)
      .whenData(SpendingAnalytics.fromTransactions);
});
