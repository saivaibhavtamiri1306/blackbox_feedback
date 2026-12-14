import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/feedback/models/feedback_entry.dart';

class DatabaseService {
  static const _dbName = 'blackbox_feedback.db';
  static const _dbVersion = 1;
  static const _feedbackTable = 'feedback_entries';
  static const _auditTable = 'export_audit_logs';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.rawQuery('PRAGMA journal_mode = WAL');
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_feedbackTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            device_owner_name TEXT NOT NULL,
            device_owner_email TEXT NOT NULL,
            user_name TEXT NOT NULL,
            user_email TEXT NOT NULL,
            user_contact TEXT NOT NULL,
            bug_title TEXT NOT NULL,
            bug_description TEXT NOT NULL,
            user_device TEXT NOT NULL,
            media_paths TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_feedback_created_at ON $_feedbackTable (created_at DESC)',
        );

        await db.execute('''
          CREATE TABLE $_auditTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            owner_email TEXT NOT NULL,
            record_count INTEGER NOT NULL,
            file_name TEXT NOT NULL,
            sha256_hash TEXT NOT NULL,
            exported_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertFeedback(FeedbackEntry entry) async {
    final db = await database;
    return db.insert(
      _feedbackTable,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FeedbackEntry>> getAllFeedbacks() async {
    final db = await database;
    final maps = await db.query(_feedbackTable, orderBy: 'created_at DESC');
    return maps.map(FeedbackEntry.fromMap).toList();
  }

  Future<int> getFeedbackCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM $_feedbackTable');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> logExport({
    required String ownerEmail,
    required int recordCount,
    required String fileName,
    required String sha256Hash,
  }) async {
    final db = await database;
    await db.insert(_auditTable, {
      'owner_email': ownerEmail,
      'record_count': recordCount,
      'file_name': fileName,
      'sha256_hash': sha256Hash,
      'exported_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getRecentExports() async {
    final db = await database;
    return db.query(_auditTable, orderBy: 'exported_at DESC', limit: 5);
  }
}
