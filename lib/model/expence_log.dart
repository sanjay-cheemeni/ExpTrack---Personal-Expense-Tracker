import 'dart:convert';
import 'package:expence_tracker/model/enums/transaction_type.dart';

class ExpenseLog {
  final int? id;
  final int accountId;
  final int categoryId;      // required, single
  final int? userId;         // optional, single
  final List<int> labelIds;  // optional (empty list = none), max 5
  final double amount;
  final TransactionType transactionType;
  final String? notes;
  final DateTime? dueDate;
  final bool isSettled;
  final DateTime createdAt;

  ExpenseLog({
    this.id,
    required this.accountId,
    required this.categoryId,
    this.userId,
    List<int>? labelIds,
    required this.amount,
    required this.transactionType,
    this.notes,
    this.dueDate,
    this.isSettled = false,
    required this.createdAt,
  }) : labelIds = labelIds ?? const [],
       assert(
         (labelIds ?? const []).length <= 5,
         'A log can have at most 5 labels',
       );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'accountId': accountId,
      'categoryId': categoryId,
      'userId': userId,
      'labelIds': jsonEncode(labelIds),
      'amount': amount,
      'transactionType': transactionType.dbValue,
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
      categoryId: map['categoryId'] as int,
      userId: map['userId'] as int?,
      labelIds: map['labelIds'] != null
          ? List<int>.from(jsonDecode(map['labelIds'] as String) as List)
          : const [],
      amount: (map['amount'] as num).toDouble(),
      transactionType: TransactionTypeX.fromDbValue(map['transactionType'] as String),
      notes: map['notes'] as String?,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate'] as String) : null,
      isSettled: (map['isSettled'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  ExpenseLog copyWith({
    int? id,
    int? accountId,
    int? categoryId,
    int? userId,
    List<int>? labelIds,
    double? amount,
    TransactionType? transactionType,
    String? notes,
    DateTime? dueDate,
    bool? isSettled,
    DateTime? createdAt,
  }) {
    return ExpenseLog(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      userId: userId ?? this.userId,
      labelIds: labelIds ?? this.labelIds,
      amount: amount ?? this.amount,
      transactionType: transactionType ?? this.transactionType,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}