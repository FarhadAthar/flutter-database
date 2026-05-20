import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    final existingDatabase = _database;
    if (existingDatabase != null) return existingDatabase;

    _database = await _initDB(AppConstants.databaseName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertData(DataModel data) async {
    final db = await database;
    return db.insert(AppConstants.usersTable, data.toJson());
  }

  Future<List<DataModel>> getAllData() async {
    final db = await database;
    final result = await db.query(
      AppConstants.usersTable,
      orderBy: AppConstants.orderByName,
    );

    return result.map(DataModel.fromJson).toList();
  }

  Future<int> updateData(int id, DataModel data) async {
    final db = await database;
    return db.update(
      AppConstants.usersTable,
      data.toJson(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteData(int id) async {
    final db = await database;
    return db.delete(AppConstants.usersTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) return;

    await db.close();
    _database = null;
  }
}
