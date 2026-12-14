import 'package:flutter/foundation.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

@immutable
class CategoryBudget {
  const CategoryBudget({
    required this.category,
    required this.monthlyLimitInCents,
    required this.updatedAt,
    this.id,
  });

  final int? id;
  final TransactionCategory category;
  final int monthlyLimitInCents;
  final DateTime updatedAt;

  double get monthlyLimit => monthlyLimitInCents / 100;

  double ratioForSpent(int spentInCents) {
    if (monthlyLimitInCents <= 0) return 0;
    return spentInCents / monthlyLimitInCents;
  }

  bool isOverLimit(int spentInCents) => spentInCents > monthlyLimitInCents;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryBudget &&
        other.id == id &&
        other.category == category &&
        other.monthlyLimitInCents == monthlyLimitInCents &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(id, category, monthlyLimitInCents, updatedAt);
}
