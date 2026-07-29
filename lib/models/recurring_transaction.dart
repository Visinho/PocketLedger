import 'ledger_transaction.dart';

enum RecurrenceFrequency { weekly, monthly, yearly }

class RecurringTransaction {
  const RecurringTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.frequency,
    required this.nextDueDate,
    this.note = '',
    this.enabled = true,
  });

  final String id;
  final String title;
  final double amount;
  final String category;
  final TransactionType type;
  final RecurrenceFrequency frequency;
  final DateTime nextDueDate;
  final String note;
  final bool enabled;

  RecurringTransaction copyWith({
    String? title,
    double? amount,
    String? category,
    TransactionType? type,
    RecurrenceFrequency? frequency,
    DateTime? nextDueDate,
    String? note,
    bool? enabled,
  }) => RecurringTransaction(
        id: id,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        type: type ?? this.type,
        frequency: frequency ?? this.frequency,
        nextDueDate: nextDueDate ?? this.nextDueDate,
        note: note ?? this.note,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'type': type.name,
        'frequency': frequency.name,
        'nextDueDate': nextDueDate.toIso8601String(),
        'note': note,
        'enabled': enabled,
      };

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) => RecurringTransaction(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: json['category'] as String,
        type: TransactionType.values.firstWhere((value) => value.name == json['type']),
        frequency: RecurrenceFrequency.values.firstWhere((value) => value.name == json['frequency']),
        nextDueDate: DateTime.parse(json['nextDueDate'] as String),
        note: (json['note'] as String?) ?? '',
        enabled: (json['enabled'] as bool?) ?? true,
      );
}
