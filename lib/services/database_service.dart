import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note_model.dart';
import '../models/habit_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  factory DatabaseService() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'daily_trace.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content TEXT,
            date TEXT,
            mood TEXT,
            energyLevel REAL,
            isCatchUp INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            icon TEXT,
            description TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE habit_logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habitId INTEGER,
            date TEXT,
            isCompleted INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertNote(Note note) async {
    final db = await database;
    return await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notes', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<Note?> getNoteByDate(DateTime date) async {
    final db = await database;
    String dateString = date.toIso8601String().split('T')[0];
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: "date LIKE ?",
      whereArgs: ['$dateString%'],
    );
    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  // Habit Methods

  Future<int> insertHabit(Habit habit) async {
    final db = await database;
    return await db.insert('habits', habit.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Habit>> getHabits() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('habits');
    return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
  }

  Future<int> deleteHabit(int id) async {
    final db = await database;
    return await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> logHabit(HabitLog log) async {
    final db = await database;
    // Check if already logged for this date
    String dateString = log.date.toIso8601String().split('T')[0];
    final existing = await db.query(
      'habit_logs',
      where: 'habitId = ? AND date LIKE ?',
      whereArgs: [log.habitId, '$dateString%'],
    );

    if (existing.isNotEmpty) {
      if (!log.isCompleted) {
         // If toggling off, delete the log
         return await db.delete('habit_logs', where: 'id = ?', whereArgs: [existing.first['id']]);
      }
      return existing.first['id'] as int;
    }

    if (log.isCompleted) {
      return await db.insert('habit_logs', log.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return 0;
  }

  Future<List<HabitLog>> getHabitLogs(DateTime date) async {
    final db = await database;
    String dateString = date.toIso8601String().split('T')[0];
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'date LIKE ?',
      whereArgs: ['$dateString%'],
    );
    return List.generate(maps.length, (i) => HabitLog.fromMap(maps[i]));
  }

  Future<List<HabitLog>> getAllHabitLogs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('habit_logs');
    return List.generate(maps.length, (i) => HabitLog.fromMap(maps[i]));
  }
}
