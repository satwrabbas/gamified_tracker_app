import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    // قاعدة بيانات جديدة v3 لإضافة التاريخ
    _database = await _initDB('rpg_game_v3.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // جلب تاريخ اليوم بصيغة (YYYY-MM-DD)
    String today = DateTime.now().toIso8601String().split('T')[0];

    // جدول اللاعب الآن يحتوي على last_reset_date
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        level INTEGER NOT NULL,
        xp REAL NOT NULL,
        hp INTEGER NOT NULL,
        last_reset_date TEXT NOT NULL
      )
    ''');
    
    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        xp_reward REAL NOT NULL,
        damage_penalty INTEGER NOT NULL,
        is_completed INTEGER NOT NULL
      )
    ''');

    await db.insert('players', {
      'level': 1, 
      'xp': 0.0, 
      'hp': 100, 
      'last_reset_date': today // حفظ تاريخ أول تشغيل
    });
  }

  // ================= دوال اللاعب =================
  Future<Map<String, dynamic>?> getPlayer() async {
    final db = await instance.database;
    final result = await db.query('players', limit: 1);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  // أضفنا lastResetDate لكي يتحدث في قاعدة البيانات
  Future<void> updatePlayer(int level, double xp, int hp, String lastResetDate) async {
    final db = await instance.database;
    await db.update(
      'players',
      {'level': level, 'xp': xp, 'hp': hp, 'last_reset_date': lastResetDate},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // ================= دوال العادات =================
  Future<List<Map<String, dynamic>>> getHabits() async {
    final db = await instance.database;
    return await db.query('habits');
  }

  Future<int> insertHabit(Map<String, dynamic> habit) async {
    final db = await instance.database;
    return await db.insert('habits', habit);
  }

  Future<void> updateHabitStatus(int id, int isCompleted) async {
    final db = await instance.database;
    await db.update('habits', {'is_completed': isCompleted}, where: 'id = ?', whereArgs: [id]);
  }

  // دالة جديدة: جلب العادات التي لم تُنجز (لحساب العقاب)
  Future<List<Map<String, dynamic>>> getUncompletedHabits() async {
    final db = await instance.database;
    return await db.query('habits', where: 'is_completed = ?', whereArgs: [0]);
  }

  // دالة جديدة: تصفير جميع العادات (لبداية يوم جديد)
  Future<void> resetAllHabits() async {
    final db = await instance.database;
    await db.update('habits', {'is_completed': 0});
  }
}