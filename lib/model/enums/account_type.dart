// lib/models/enums/account_type.dart
enum AccountType { inHand, inBank }

extension AccountTypeX on AccountType {
  String get dbValue {
    switch (this) {
      case AccountType.inHand:
        return 'in_hand';
      case AccountType.inBank:
        return 'in_bank';
    }
  }

  static AccountType fromDbValue(String value) {
    switch (value) {
      case 'in_hand':
        return AccountType.inHand;
      case 'in_bank':
        return AccountType.inBank;
      default:
        throw ArgumentError('Unknown AccountType: $value');
    }
  }
}