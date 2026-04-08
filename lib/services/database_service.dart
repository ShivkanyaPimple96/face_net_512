// lib/services/database_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/face_record.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'face_records.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE faces (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            name        TEXT    NOT NULL,
            embedding   TEXT    NOT NULL,
            image_path  TEXT,
            created_at  TEXT    NOT NULL
          )
        ''');
      },
    );
  }

  static Future<int> insertFace(FaceRecord record) async {
    final db = await database;
    return db.insert(
      'faces',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<FaceRecord>> getAllFaces() async {
    final db = await database;
    final maps = await db.query('faces', orderBy: 'created_at DESC');
    return maps.map(FaceRecord.fromMap).toList();
  }

  static Future<void> deleteFace(int id) async {
    final db = await database;
    await db.delete('faces', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> clearAll() async {
    final db = await database;
    await db.delete('faces');
  }
}
