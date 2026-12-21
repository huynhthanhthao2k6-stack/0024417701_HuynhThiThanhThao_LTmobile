import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';

class DatabaseService {
  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  // Định vị tệp users.db và tạo bảng Users
  Future<Database> initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/users.db';

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Users(
            id TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            age INTEGER
          )
        ''');
      },
    );
  }

  // 1. Create - Thêm người dùng mới
  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert(
      'Users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 2. Read - Lấy danh sách toàn bộ người dùng
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('Users');
    return maps.map((map) => UserModel.fromJson(map)).toList();
  }

  // 3. Update - Cập nhật thông tin người dùng
  Future<int> editUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'Users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // 4. Delete - Xóa người dùng theo id
  Future<int> deleteUser(String id) async {
    final db = await database;
    return await db.delete('Users', where: 'id = ?', whereArgs: [id]);
  }
}
