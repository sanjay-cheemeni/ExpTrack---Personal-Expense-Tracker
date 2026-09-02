import 'package:expence_tracker/model/enums/account_type.dart';

class Account {
  final int? id;
  final String name;
  final AccountType accountType;
  final double balance;
  final DateTime createdAt;
  final double lastBalance;

  Account({
    this.id,
    required this.name,
    required this.accountType,
    required this.balance,
    required this.createdAt,
    required this.lastBalance,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'accountType': accountType.dbValue,
      'balance': balance,
      'createdAt': createdAt.toIso8601String(),
      'last_balance': lastBalance
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as int?,
      name: map['name'] as String,
      accountType: AccountTypeX.fromDbValue(map['accountType'] as String),
      balance: (map['balance'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastBalance: (map['last_balance'] ?? map['balance'] as num).toDouble(),
    );
  }

  Account copyWith({
    int? id,
    String? name,
    AccountType? accountType,
    double? balance,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      lastBalance: this.lastBalance,
    );
  }
}
