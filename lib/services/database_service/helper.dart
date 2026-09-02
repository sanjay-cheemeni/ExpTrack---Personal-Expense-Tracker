// String constants
import 'package:expence_tracker/model/enums/transaction_type.dart';
import 'package:expence_tracker/model/expence_log.dart';

const String database_name = 'expence_tracker.db';
const String expenceLogTable = 'expence_log';
const String expenceAccountTable = 'expence_account';

//  Queries
class SQLQuery {
  dynamic get createAccountTable => '''CREATE TABLE $expenceAccountTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        accountType TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        last_balance REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )''';

  dynamic get createExpenceLogTable =>
      '''CREATE TABLE $expenceLogTable (
        id INTEGER PRIMARY KEY,
        accountId INTEGER NOT NULL,
        amount REAL NOT NULL,
        transactionType TEXT NOT NULL,
        category TEXT,
        label TEXT,
        relatedPerson TEXT,
        notes TEXT,
        dueDate TEXT,
        isSettled INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (accountId) REFERENCES $expenceAccountTable (id)
      )''';

  dynamic get createCatogoryTable => '''''';

  String insertExpenceLogQuery(ExpenseLog log) {
    return '''INSERT INTO $expenceLogTable
      (accountId, amount, transactionType, category, label, relatedPerson, notes, dueDate, isSettled, createdAt)
      VALUES
      (${log.accountId}, ${log.amount}, '${log.transactionType.dbValue}', ${_str(log.category)}, ${_str(log.label)}, ${_str(log.relatedPerson)}, ${_str(log.notes)}, ${_str(log.dueDate?.toIso8601String())}, ${log.isSettled ? 1 : 0}, '${log.createdAt.toIso8601String()}')
    ''';
  }

  String _str(String? value) =>
      value == null ? 'NULL' : "'${value.replaceAll("'", "''")}'";
}
