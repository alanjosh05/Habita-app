import 'dart:io';
import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_application_1/models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = p.join(documentsDirectory.path, 'habita_tasks.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY,
        photo BLOB,
        name TEXT NOT NULL DEFAULT '',
        bio TEXT NOT NULL DEFAULT '',
        photoPath TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE profile ADD COLUMN name TEXT NOT NULL DEFAULT ''");
      await db.execute("ALTER TABLE profile ADD COLUMN bio TEXT NOT NULL DEFAULT ''");
    }
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE profile ADD COLUMN photoPath TEXT");
    }
  }

  Future<void> init() async {
    await database;
  }

  // ---- Task CRUD ----

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasksForDay(DateTime day) async {
    final db = await database;
    final dateStr = Task.dateKey(day);
    final maps = await db.query(
      'tasks',
      where: 'date = ?',
      whereArgs: [dateStr],
      orderBy: 'id ASC',
    );
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<void> toggleTask(int id) async {
    final db = await database;
    final result = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      final current = result.first['isCompleted'] as int;
      await db.update(
        'tasks',
        {'isCompleted': current == 1 ? 0 : 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Analytics ----

  Future<Map<int, double>> getWeeklyCompletionData() async {
    final db = await database;
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    Map<int, double> weekData = {};
    for (int i = 0; i < 7; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      final dateStr = Task.dateKey(day);
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM tasks WHERE date = ? AND isCompleted = 1',
        [dateStr],
      );
      weekData[i] = (result.first['count'] as int).toDouble();
    }
    return weekData;
  }

  Future<double> getTodayCompletionPercentage() async {
    final db = await database;
    final dateStr = Task.dateKey(DateTime.now());

    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE date = ?',
      [dateStr],
    );
    final total = totalResult.first['count'] as int;
    if (total == 0) return 0.0;

    final completedResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE date = ? AND isCompleted = 1',
      [dateStr],
    );
    final completed = completedResult.first['count'] as int;

    return completed / total;
  }

  // ---- Profile Photo (file-based) ----

  Future<void> saveProfilePhoto(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = p.join(dir.path, 'profile_photo.jpg');
    await File(filePath).writeAsBytes(bytes);

    final db = await database;
    final existing = await db.query('profile', columns: ['id'], where: 'id = 1');
    if (existing.isEmpty) {
      await db.insert('profile', {'id': 1, 'photoPath': filePath});
    } else {
      await db.update('profile', {'photoPath': filePath}, where: 'id = 1');
    }
  }

  Future<Uint8List?> getProfilePhoto() async {
    final db = await database;
    final result = await db.query('profile', columns: ['photoPath'], where: 'id = 1');
    if (result.isNotEmpty && result.first['photoPath'] != null) {
      final filePath = result.first['photoPath'] as String;
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    }
    return null;
  }

  // ---- Profile Info ----

  Future<void> saveProfileInfo({required String name, required String bio}) async {
    final db = await database;
    final existing = await db.query('profile', columns: ['id'], where: 'id = 1');
    if (existing.isEmpty) {
      await db.insert('profile', {'id': 1, 'name': name, 'bio': bio});
    } else {
      await db.update('profile', {'name': name, 'bio': bio}, where: 'id = 1');
    }
  }

  Future<Map<String, String>> getProfileInfo() async {
    final db = await database;
    final result = await db.query('profile', columns: ['name', 'bio'], where: 'id = 1');
    if (result.isNotEmpty) {
      return {
        'name': (result.first['name'] as String?) ?? '',
        'bio': (result.first['bio'] as String?) ?? '',
      };
    }
    return {'name': '', 'bio': ''};
  }

  // ---- Profile Stats ----

  Future<int> getTotalTasksCompleted() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE isCompleted = 1',
    );
    return result.first['count'] as int;
  }

  Future<int> getTotalTasks() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks',
    );
    return result.first['count'] as int;
  }

  Future<int> getCurrentStreak() async {
    final db = await database;
    int streak = 0;
    DateTime day = DateTime.now();

    while (true) {
      final dateStr = Task.dateKey(day);
      final total = await db.rawQuery(
        'SELECT COUNT(*) as count FROM tasks WHERE date = ?',
        [dateStr],
      );
      final totalCount = total.first['count'] as int;
      if (totalCount == 0) break;

      final completed = await db.rawQuery(
        'SELECT COUNT(*) as count FROM tasks WHERE date = ? AND isCompleted = 1',
        [dateStr],
      );
      final completedCount = completed.first['count'] as int;
      if (completedCount < totalCount) break;

      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
