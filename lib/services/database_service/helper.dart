import 'package:expence_tracker/model/expence_log.dart';

// String constants
const String database_name = 'expence_tracker.db';

const String expenceAccountTable = 'expence_account';
const String categoryTable = 'category';
const String labelTable = 'label';
const String userTable = 'expence_user';
const String expenceLogTable = 'expence_log';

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

  dynamic get createCategoryTable => '''CREATE TABLE $categoryTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER
      )''';

  dynamic get createLabelTable => '''CREATE TABLE $labelTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )''';

  dynamic get createUserTable => '''CREATE TABLE $userTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )''';

  // categoryId: required, single | userId: optional, single
  // labelIds: optional, JSON-encoded array of label ids, max 5 (enforced in app layer)
  dynamic get createExpenceLogTable => '''CREATE TABLE $expenceLogTable (
        id INTEGER PRIMARY KEY,
        accountId INTEGER NOT NULL,
        categoryId INTEGER NOT NULL,
        userId INTEGER,
        labelIds TEXT,
        amount REAL NOT NULL,
        transactionType TEXT NOT NULL,
        notes TEXT,
        dueDate TEXT,
        isSettled INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (accountId) REFERENCES $expenceAccountTable (id),
        FOREIGN KEY (categoryId) REFERENCES $categoryTable (id),
        FOREIGN KEY (userId) REFERENCES $userTable (id)
      )''';

  String insertExpenceLogQuery(ExpenseLog log) {
    return '''INSERT INTO $expenceLogTable
      (accountId, categoryId, userId, labelIds, amount, transactionType, notes, dueDate, isSettled, createdAt)
      VALUES
      (${log.accountId}, ${log.categoryId}, ${log.userId ?? 'NULL'}, ${_str(_encodeLabelIds(log.labelIds))}, ${log.amount}, '${log.transactionType}', ${_str(log.notes)}, ${_str(log.dueDate?.toIso8601String())}, ${log.isSettled ? 1 : 0}, '${log.createdAt.toIso8601String()}')
    ''';
  }

  String? _encodeLabelIds(List<int> labelIds) =>
      labelIds.isEmpty ? null : labelIds.toString();

  String _str(String? value) =>
      value == null ? 'NULL' : "'${value.replaceAll("'", "''")}'";
}