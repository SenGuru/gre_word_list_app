import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart';

class WordDatabase {
  static final WordDatabase instance = WordDatabase._init();
  static Database? _database;

  WordDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wordlist.sqlitedb');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    await _copyDatabaseFromAssets(fileName, path);
    return await openDatabase(path, version: 1);
  }

  Future<void> _copyDatabaseFromAssets(String fileName, String targetPath) async {
    final exists = await File(targetPath).exists();
    if (!exists) {
      final data = await rootBundle.load('assets/$fileName'); // Access file from assets
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes); // Copy file to the device's local storage
    }
  }

  Future<Map<String, String>?> getWord(int recordId) async {
    final db = await instance.database;
    final result = await db.query(
      'wordlist',
      columns: ['word', 'meanings'],
      where: 'recordid = ?',
      whereArgs: [recordId],
    );

    if (result.isNotEmpty) {
      return {
        'word': result.first['word'] as String,
        'meanings': result.first['meanings'] as String,
      };
    }
    return null;
  }

  Future<List<Map<String, String>>> getWordsBySet(int setNumber) async {
    final db = await instance.database;
    final result = await db.query(
      'wordlist',
      columns: ['word', 'meanings'],
      where: 'setnumber = ?',
      whereArgs: [setNumber],
    );

    return result.map((row) {
      return {
        'word': row['word'] as String,
        'meanings': row['meanings'] as String,
      };
    }).toList();
  }

  Future<List<Map<String, String>>> getHardWords() async {
    final db = await instance.database;
    final result = await db.query(
      'wordlist',
      columns: ['word', 'meanings'],
      where: 'hardness = ?',
      whereArgs: [3],
    );

    return result.map((row) {
      return {
        'word': row['word'] as String,
        'meanings': row['meanings'] as String,
      };
    }).toList();
  }

  Future<int> getWordCountInSet(int setNumber) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM wordlist WHERE setnumber = ?',
      [setNumber],
    );

    if (result.isNotEmpty) {
      return result.first['count'] as int;
    }
    return 0;
  }

  Future<int> getNumberOfSets() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(DISTINCT setnumber) as count FROM wordlist');

    if (result.isNotEmpty) {
      return result.first['count'] as int;
    }
    return 0;
  }

  Future<int> getRemainingWordsInSetCount(int setNumber) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM wordlist WHERE setnumber = ? AND response = ?',
      [setNumber, 'n'],
    );

    if (result.isNotEmpty) {
      return result.first['count'] as int;
    }
    return 0;
  }

  Future<int> getFinishedWordsInSetCount(int setNumber) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM wordlist WHERE setnumber = ? AND response = ?',
      [setNumber, 'y'],
    );

    if (result.isNotEmpty) {
      return result.first['count'] as int;
    }
    return 0;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
