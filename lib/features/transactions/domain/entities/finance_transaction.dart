import 'package:flutter/foundation.dart';
import 'package:kasaflow/features/transactions/domain/entities/transaction_category.dart';

@immutable
class FinanceTransaction {
  const FinanceTransaction({
    required this.title,
    required this.amountInCents,
    required this.type,
    required this.category,
    required this.occurredAt,
    this.id,
    this.note,
  });

  final int? id;
  final String title;
  final int amountInCents;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime occurredAt;
  final String? note;

  double get amount => amountInCents / 100;

  FinanceTransaction copyWith({
    int? id,
    String? title,
    int? amountInCents,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? occurredAt,
    String? note,
  }) {
    return FinanceTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amountInCents: amountInCents ?? this.amountInCents,
      type: type ?? this.type,
      category: category ?? this.category,
      occurredAt: occurredAt ?? this.occurredAt,
      note: note ?? this.note,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FinanceTransaction &&
        other.id == id &&
        other.title == title &&
        other.amountInCents == amountInCents &&
        other.type == type &&
        other.category == category &&
        other.occurredAt == occurredAt &&
        other.note == note;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, amountInCents, type, category, occurredAt, note);
}
