import 'package:expence_tracker/model/accouont.dart';
import 'package:expence_tracker/model/expence_log.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:expence_tracker/services/database_service/helper.dart';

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
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_query.createAccountTable);
    await db.execute(_query.createExpenceLogTable);
  }

  // Operations
  Future<bool> addExpenceLog(ExpenseLog expence) async {
    try {
      final db = await DatabaseService.instance.database;
      final map = expence.toMap()..remove('id');
      await db.insert(expenceLogTable, map);

      return true;
    } on DatabaseException catch (error) {
      return false;
    }
  }

  Future<List<Account>> getAllAccounts() async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(expenceAccountTable);
    return maps.map((map) => Account.fromMap(map)).toList();
  }

  Future<bool> addAccount(Account account) async {
    try {
      final db = await DatabaseService.instance.database;
      final map = account.toMap()..remove('id');
      print('Data $map');
      await db.insert(expenceAccountTable, map);
      return true;
    } on DatabaseException catch (error) {
      return false;
    }
  }

  Future<bool> updateAccount(Account account) async {
    try {
      final db = await DatabaseService.instance.database;
      final map = account.toMap();
      final count = await db.update(
        expenceAccountTable,
        map,
        where: 'id = ?',
        whereArgs: [account.id],
      );
      return count > 0;
    } on DatabaseException catch (error) {
      return false;
    }
  }

  Future<bool> deleteAccount(int id) async {
    try {
      final db = await DatabaseService.instance.database;
      final count = await db.delete(
        expenceAccountTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } on DatabaseException catch (error) {
      return false;
    }
  }
}
