import 'dart:convert';

import 'package:ExpTrack/model/accouont.dart';
import 'package:ExpTrack/model/category.dart';
import 'package:ExpTrack/model/enums/transaction_type.dart';
import 'package:ExpTrack/model/expence_log.dart';
import 'package:ExpTrack/model/label.dart';
import 'package:ExpTrack/model/user.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:ExpTrack/services/database_service/helper.dart';

class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();
  final SQLQuery _query = SQLQuery();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, database_name);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_query.createAccountTable);
    await db.execute(_query.createCategoryTable);
    await db.execute(_query.createLabelTable);
    await db.execute(_query.createUserTable);
    await db.execute(_query.createExpenceLogTable);

    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final batch = db.batch();

    for (final category in _defaultCategories) {
      batch.insert(categoryTable, category);
    }
    for (final label in _defaultLabels) {
      batch.insert(labelTable, label);
    }

    await batch.commit(noResult: true);
  }

  // id omitted so SQLite autoincrements starting at 1
  static final List<Map<String, Object?>> _defaultCategories = [
    {'name': 'Food & Dining', 'color': 0xFFEF5350},
    {'name': 'Groceries', 'color': 0xFF66BB6A},
    {'name': 'Transport', 'color': 0xFF42A5F5},
    {'name': 'Shopping', 'color': 0xFFAB47BC},
    {'name': 'Bills & Utilities', 'color': 0xFFFFA726},
    {'name': 'Entertainment', 'color': 0xFF26C6DA},
    {'name': 'Health', 'color': 0xFFEC407A},
    {'name': 'Rent', 'color': 0xFF8D6E63},
    {'name': 'Salary', 'color': 0xFF9CCC65},
    {'name': 'Transfer', 'color': 0xFF78909C},
    {'name': 'Other', 'color': 0xFFBDBDBD},
  ];

  static final List<Map<String, Object?>> _defaultLabels = [
    {'name': 'Personal'},
    {'name': 'Work'},
    {'name': 'Family'},
    {'name': 'Urgent'},
    {'name': 'Recurring'},
  ];

  // ---------------- Account ----------------

  Future<List<Account>> getAllAccounts() async {
    final db = await database;
    final maps = await db.query(expenceAccountTable);
    return maps.map((map) => Account.fromMap(map)).toList();
  }

  Future<bool> addAccount(Account account) async {
    try {
      final db = await database;
      final map = account.toMap()..remove('id');
      await db.insert(expenceAccountTable, map);
      return true;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> updateAccount(Account account) async {
    try {
      final db = await database;
      final map = account.toMap();
      final count = await db.update(
        expenceAccountTable,
        map,
        where: 'id = ?',
        whereArgs: [account.id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> deleteAccount(int id) async {
    try {
      final db = await database;
      final count = await db.delete(
        expenceAccountTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  // ---------------- Category ----------------

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final maps = await db.query(categoryTable);
    return maps.map((map) => Category.fromJson(map)).toList();
  }

  Future<bool> addCategory(Category category) async {
    try {
      final db = await database;
      final map = category.toMap()..remove('id');
      await db.insert(categoryTable, map);
      return true;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      final db = await database;
      final count = await db.update(
        categoryTable,
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final db = await database;
      final count = await db.delete(
        categoryTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  // ---------------- Label ----------------

  Future<List<Label>> getAllLabels() async {
    final db = await database;
    final maps = await db.query(labelTable);
    return maps.map((map) => Label.fromJson(map)).toList();
  }

  Future<bool> addLabel(Label label) async {
    try {
      final db = await database;
      final map = label.toMap()..remove('id');
      await db.insert(labelTable, map);
      return true;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> updateLabel(Label label) async {
    try {
      final db = await database;
      final count = await db.update(
        labelTable,
        label.toMap(),
        where: 'id = ?',
        whereArgs: [label.id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  /// Deletes the label AND strips its id out of every log's labelIds list,
  /// so no expence_log row is left pointing at an id that no longer exists.
  Future<bool> deleteLabel(int id) async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        final logs = await txn.query(
          expenceLogTable,
          columns: ['id', 'labelIds'],
          where: 'labelIds LIKE ?',
          whereArgs: ['%$id%'], // cheap pre-filter, verified precisely below
        );

        for (final row in logs) {
          final raw = row['labelIds'] as String?;
          if (raw == null) continue;
          final ids = List<int>.from(jsonDecode(raw) as List);
          if (!ids.contains(id))
            continue; // guard against false LIKE match, e.g. id=1 matching 12

          final updatedIds = ids.where((e) => e != id).toList();
          await txn.update(
            expenceLogTable,
            {'labelIds': updatedIds.isEmpty ? null : jsonEncode(updatedIds)},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }

        await txn.delete(labelTable, where: 'id = ?', whereArgs: [id]);
      });
      return true;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  // ---------------- User ----------------

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final maps = await db.query(userTable);
    return maps.map((map) => User.fromJson(map)).toList();
  }

  Future<bool> addUser(User user) async {
    try {
      final db = await database;
      final map = user.toMap()..remove('id');
      await db.insert(userTable, map);
      return true;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      final db = await database;
      final count = await db.update(
        userTable,
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final db = await database;
      final count = await db.delete(
        userTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  // ---------------- Expense Log ----------------

  Future<bool> addExpenceLog(ExpenseLog expence) async {
    if (expence.labelIds.length > 5) {
      throw ArgumentError('A log can have at most 5 labels');
    }

    try {
      final db = await database;

      await db.transaction((txn) async {
        // Lock in the account's current balance before mutating anything
        final accountMaps = await txn.query(
          expenceAccountTable,
          where: 'id = ?',
          whereArgs: [expence.accountId],
        );
        if (accountMaps.isEmpty) {
          throw StateError('Account ${expence.accountId} not found');
        }
        final currentBalance = (accountMaps.first['balance'] as num).toDouble();

        final debit = isDebitType(expence.transactionType);
        final newBalance = debit
            ? currentBalance - expence.amount
            : currentBalance + expence.amount;

        // Insert the log
        final logMap = expence.toMap()..remove('id');
        await txn.insert(expenceLogTable, logMap);

        // Update the account balance, tracking the previous value as last_balance
        await txn.update(
          expenceAccountTable,
          {'balance': newBalance, 'last_balance': currentBalance},
          where: 'id = ?',
          whereArgs: [expence.accountId],
        );
      });

      return true;
    } on DatabaseException catch (_) {
      return false;
    } on StateError catch (_) {
      return false;
    }
  }

  Future<bool> updateExpenceLog(ExpenseLog expence) async {
    if (expence.labelIds.length > 5) {
      throw ArgumentError('A log can have at most 5 labels');
    }
    try {
      final db = await database;
      final map = expence.toMap();
      final count = await db.update(
        expenceLogTable,
        map,
        where: 'id = ?',
        whereArgs: [expence.id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<bool> deleteExpenceLog(int id) async {
    try {
      final db = await database;
      final count = await db.delete(
        expenceLogTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } on DatabaseException catch (_) {
      return false;
    }
  }

  Future<List<ExpenseLog>> getAllExpenceLogs() async {
    final db = await database;
    final maps = await db.query(expenceLogTable, orderBy: 'createdAt DESC');
    return maps.map((map) => ExpenseLog.fromMap(map)).toList();
  }

  Future<ExpenseLog?> getExpenceLogById(int id) async {
    final db = await database;
    final maps = await db.query(
      expenceLogTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return ExpenseLog.fromMap(maps.first);
  }

  /// Fetch a log's category/user/labels resolved into their full objects,
  /// rather than just ids — handy for detail screens.
  Future<Category?> getCategoryForLog(ExpenseLog log) async {
    final db = await database;
    final maps = await db.query(
      categoryTable,
      where: 'id = ?',
      whereArgs: [log.categoryId],
    );
    if (maps.isEmpty) return null;
    return Category.fromJson(maps.first);
  }

  Future<User?> getUserForLog(ExpenseLog log) async {
    if (log.userId == null) return null;
    final db = await database;
    final maps = await db.query(
      userTable,
      where: 'id = ?',
      whereArgs: [log.userId],
    );
    if (maps.isEmpty) return null;
    return User.fromJson(maps.first);
  }

  Future<List<Label>> getLabelsForLog(ExpenseLog log) async {
    if (log.labelIds.isEmpty) return [];
    final db = await database;
    final placeholders = List.filled(log.labelIds.length, '?').join(',');
    final maps = await db.rawQuery(
      'SELECT * FROM $labelTable WHERE id IN ($placeholders)',
      log.labelIds,
    );
    return maps.map((map) => Label.fromJson(map)).toList();
  }
}
