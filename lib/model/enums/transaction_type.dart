// lib/models/enums/transaction_type.dart
enum TransactionType { debit, credit }

extension TransactionTypeX on TransactionType {
  String get dbValue => this == TransactionType.debit ? 'debit' : 'credit';

  static TransactionType fromDbValue(String value) {
    return value == 'debit' ? TransactionType.debit : TransactionType.credit;
  }
}

bool isDebitType(TransactionType type) {
  final n = type.name.toLowerCase();
  return n.contains('debit') || n.contains('expense');
}