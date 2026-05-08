import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/task_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  factory DBHelper() => _instance;
  DBHelper._internal();

  // Inisialisasi database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'agenda_nusantara.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Buat tabel saat pertama kali app dibuka
  Future<void> _onCreate(Database db, int version) async {
    // Tabel tugas
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT,
        due_date TEXT NOT NULL,
        kategori TEXT NOT NULL,
        is_done INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabel user untuk login & password
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Insert user default: username=user, password=user
    await db.insert('users', {
      'username': 'user',
      'password': 'user',
    });
  }

  // ==================== USER ====================

  Future<bool> login(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'password = ?',
      whereArgs: [oldPassword],
    );
    if (result.isEmpty) return false;

    await db.update(
      'users',
      {'password': newPassword},
      where: 'password = ?',
      whereArgs: [oldPassword],
    );
    return true;
  }

  // ==================== TASKS ====================

  // Insert tugas baru
  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  // Ambil semua tugas
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'created_at DESC');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Ambil tugas berdasarkan kategori
  Future<List<Task>> getTasksByKategori(String kategori) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'kategori = ?',
      whereArgs: [kategori],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Toggle status selesai
  Future<void> toggleTaskDone(int id, int isDone) async {
    final db = await database;
    await db.update(
      'tasks',
      {'is_done': isDone},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Hapus tugas
  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Hitung total tugas selesai
  Future<int> countDone() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM tasks WHERE is_done = 1');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Hitung total tugas belum selesai
  Future<int> countNotDone() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM tasks WHERE is_done = 0');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Data grafik: tugas selesai per hari dalam rentang [startDate, endDate]
  // Format tanggal: 'yyyy-MM-dd'. Jika null, ambil 7 hari terakhir.
  Future<Map<String, int>> getDonePerDay({
    String? startDate,
    String? endDate,
  }) async {
    final db = await database;

    late List<Map<String, Object?>> result;

    if (startDate != null && endDate != null) {
      // Filter sesuai rentang minggu yang dipilih
      result = await db.rawQuery('''
        SELECT substr(created_at, 1, 10) as day, COUNT(*) as count
        FROM tasks
        WHERE is_done = 1
          AND substr(created_at, 1, 10) >= ?
          AND substr(created_at, 1, 10) <= ?
        GROUP BY day
        ORDER BY day ASC
      ''', [startDate, endDate]);
    } else {
      // Fallback: semua data yang sudah selesai, dikelompokkan per hari
      result = await db.rawQuery('''
        SELECT substr(created_at, 1, 10) as day, COUNT(*) as count
        FROM tasks
        WHERE is_done = 1
        GROUP BY day
        ORDER BY day DESC
        LIMIT 7
      ''');
    }

    final Map<String, int> data = {};
    for (final row in result) {
      data[row['day'].toString()] = (row['count'] as int);
    }
    return data;
  }

  // Ambil tugas 30 hari ke depan untuk klasifikasi beranda
  Future<List<Task>> getTasksNext30Days() async {
    final db = await database;
    final today = DateTime.now();
    final limit = today.add(const Duration(days: 30));
    final maps = await db.query(
      'tasks',
      where: 'due_date >= ? AND due_date <= ? AND is_done = 0',
      whereArgs: [
        today.toIso8601String().substring(0, 10),
        limit.toIso8601String().substring(0, 10),
      ],
      orderBy: 'due_date ASC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }
}