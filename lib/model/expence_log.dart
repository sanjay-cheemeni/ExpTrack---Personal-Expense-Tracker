import 'package:expence_tracker/model/enums/transaction_type.dart';

class ExpenseLog {
  final int? id;
  final int accountId;
  final double amount;
  final TransactionType transactionType;
  final String? category;
  final String? label;
  final String? relatedPerson;
  final String? notes;
  final DateTime? dueDate;
  final bool isSettled;
  final DateTime createdAt;

  ExpenseLog({
    this.id,
    required this.accountId,
    required this.amount,
    required this.transactionType,
    this.category,
    this.label,
    this.relatedPerson,
    this.notes,
    this.dueDate,
    this.isSettled = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'amount': amount,
      'transactionType': transactionType.dbValue,
      'category': category,
      'label': label,
      'relatedPerson': relatedPerson,
      'notes': notes,
      'dueDate': dueDate?.toIso8601String(),
      'isSettled': isSettled ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ExpenseLog.fromMap(Map<String, dynamic> map) {
    return ExpenseLog(
      id: map['id'] as int?,
      accountId: map['accountId'] as int,
      amount: (map['amount'] as num).toDouble(),
      transactionType: TransactionTypeX.fromDbValue(map['transactionType'] as String),
      category: map['category'] as String?,
      label: map['label'] as String?,
      relatedPerson: map['relatedPerson'] as String?,
      notes: map['notes'] as String?,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate'] as String) : null,
      isSettled: (map['isSettled'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  ExpenseLog copyWith({
    int? id,
    int? accountId,
    double? amount,
    TransactionType? transactionType,
    String? category,
    String? label,
    String? relatedPerson,
    String? notes,
    DateTime? dueDate,
    bool? isSettled,
    DateTime? createdAt,
  }) {
    return ExpenseLog(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      amount: amount ?? this.amount,
      transactionType: transactionType ?? this.transactionType,
      category: category ?? this.category,
      label: label ?? this.label,
      relatedPerson: relatedPerson ?? this.relatedPerson,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}