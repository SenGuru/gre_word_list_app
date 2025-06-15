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
    
    return await openDatabase(
      path, 
      version: 3, // Updated version for notes table
      onCreate: _createAllTables,
      onUpgrade: _onUpgrade,
      onOpen: _onOpen, // Add this to ensure tables exist
    );
  }

  Future<void> _copyDatabaseFromAssets(String fileName, String targetPath) async {
    final exists = await File(targetPath).exists();
    if (!exists) {
      final data = await rootBundle.load('assets/$fileName');
      final bytes = data.buffer.asUint8List();
      await File(targetPath).writeAsBytes(bytes);
    }
  }

  // This runs every time the database is opened
  Future<void> _onOpen(Database db) async {
    // Ensure all our custom tables exist
    await _createProgressTables(db, 3);
  }

  // Create all tables (called during onCreate)
  Future<void> _createAllTables(Database db, int version) async {
    await _createProgressTables(db, version);
  }

  // Create progress tracking tables
  Future<void> _createProgressTables(Database db, int version) async {
    // Create user_word_progress table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_word_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        word TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'unseen',
        attempts INTEGER DEFAULT 0,
        correct_attempts INTEGER DEFAULT 0,
        last_seen INTEGER,
        created_at INTEGER,
        updated_at INTEGER,
        UNIQUE(user_id, word)
      )
    ''');

    // Create user_bookmarks table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        word TEXT NOT NULL,
        created_at INTEGER,
        UNIQUE(user_id, word)
      )
    ''');

    // Create user_statistics table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_statistics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        total_words_seen INTEGER DEFAULT 0,
        words_mastered INTEGER DEFAULT 0,
        total_attempts INTEGER DEFAULT 0,
        correct_attempts INTEGER DEFAULT 0,
        study_streak INTEGER DEFAULT 0,
        last_study_date INTEGER,
        created_at INTEGER,
        updated_at INTEGER
      )
    ''');

    // Create user_word_notes table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_word_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        word TEXT NOT NULL,
        note TEXT NOT NULL,
        created_at INTEGER,
        updated_at INTEGER,
        UNIQUE(user_id, word)
      )
    ''');

    print("All progress tables created successfully");
  }

  // Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print("Upgrading database from version $oldVersion to $newVersion");
    
    if (oldVersion < 2) {
      await _createProgressTables(db, newVersion);
    }
    if (oldVersion < 3) {
      // Ensure notes table exists
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_word_notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          word TEXT NOT NULL,
          note TEXT NOT NULL,
          created_at INTEGER,
          updated_at INTEGER,
          UNIQUE(user_id, word)
        )
      ''');
      print("Notes table created in upgrade");
    }
  }

  // Helper method to check if table exists
  Future<bool> _tableExists(Database db, String tableName) async {
    var result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'"
    );
    return result.isNotEmpty;
  }

  // ORIGINAL WORD METHODS (keeping your existing functionality)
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

  // PROGRESS TRACKING METHODS

  // Get words by set with progress info
  Future<List<Map<String, dynamic>>> getWordsBySetWithProgress(int setNumber, String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.rawQuery('''
      SELECT 
        w.word,
        w.meanings,
        w.setnumber,
        COALESCE(p.status, 'unseen') as status,
        COALESCE(p.attempts, 0) as attempts,
        COALESCE(p.correct_attempts, 0) as correct_attempts,
        CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
        n.note as user_note
      FROM wordlist w
      LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
      LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
      LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
      WHERE w.setnumber = ?
      ORDER BY w.word
    ''', [userId, userId, userId, setNumber]);

    return result.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  // Get filtered words based on status
  Future<List<Map<String, dynamic>>> getFilteredWords(
    int setNumber, 
    String userId, 
    String filter // 'all', 'known', 'unknown', 'wrong', 'bookmarked'
  ) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    String query = '';
    List<dynamic> queryArgs = [];

    switch (filter.toLowerCase()) {
      case 'known':
        // Words that are mastered
        query = '''
          SELECT 
            w.word,
            w.meanings,
            w.setnumber,
            COALESCE(p.status, 'unseen') as status,
            COALESCE(p.attempts, 0) as attempts,
            COALESCE(p.correct_attempts, 0) as correct_attempts,
            CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
            n.note as user_note
          FROM wordlist w
          LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
          LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
          LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
          WHERE w.setnumber = ? AND p.status = 'mastered'
          ORDER BY w.word
        ''';
        queryArgs = [userId, userId, userId, setNumber];
        break;
        
      case 'unknown':
        // Words that are unseen (no progress record) or marked as unseen
        query = '''
          SELECT 
            w.word,
            w.meanings,
            w.setnumber,
            COALESCE(p.status, 'unseen') as status,
            COALESCE(p.attempts, 0) as attempts,
            COALESCE(p.correct_attempts, 0) as correct_attempts,
            CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
            n.note as user_note
          FROM wordlist w
          LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
          LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
          LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
          WHERE w.setnumber = ? AND (p.status IS NULL OR p.status = 'unseen')
          ORDER BY w.word
        ''';
        queryArgs = [userId, userId, userId, setNumber];
        break;
        
      case 'wrong':
        // Words that were answered incorrectly
        query = '''
          SELECT 
            w.word,
            w.meanings,
            w.setnumber,
            COALESCE(p.status, 'unseen') as status,
            COALESCE(p.attempts, 0) as attempts,
            COALESCE(p.correct_attempts, 0) as correct_attempts,
            CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
            n.note as user_note
          FROM wordlist w
          INNER JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
          LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
          LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
          WHERE w.setnumber = ? AND p.status = 'incorrect'
          ORDER BY w.word
        ''';
        queryArgs = [userId, userId, userId, setNumber];
        break;
        
      case 'bookmarked':
        // Words that are bookmarked
        query = '''
          SELECT 
            w.word,
            w.meanings,
            w.setnumber,
            COALESCE(p.status, 'unseen') as status,
            COALESCE(p.attempts, 0) as attempts,
            COALESCE(p.correct_attempts, 0) as correct_attempts,
            CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
            n.note as user_note
          FROM wordlist w
          INNER JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
          LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
          LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
          WHERE w.setnumber = ?
          ORDER BY w.word
        ''';
        queryArgs = [userId, userId, userId, setNumber];
        break;
        
      default: // 'all'
        query = '''
          SELECT 
            w.word,
            w.meanings,
            w.setnumber,
            COALESCE(p.status, 'unseen') as status,
            COALESCE(p.attempts, 0) as attempts,
            COALESCE(p.correct_attempts, 0) as correct_attempts,
            CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
            n.note as user_note
          FROM wordlist w
          LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
          LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
          LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
          WHERE w.setnumber = ?
          ORDER BY w.word
        ''';
        queryArgs = [userId, userId, userId, setNumber];
        break;
    }

    final result = await db.rawQuery(query, queryArgs);
    
    print('Filtering query for $filter in set $setNumber returned ${result.length} words');
    
    return result.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  // Record word practice attempt
  Future<void> recordWordAttempt(
    String userId, 
    String word, 
    bool isCorrect,
    {String? newStatus}
  ) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final now = DateTime.now().millisecondsSinceEpoch;

    // Determine status based on attempt
    String status = newStatus ?? (isCorrect ? 'correct' : 'incorrect');
    
    await db.execute('''
      INSERT OR REPLACE INTO user_word_progress 
      (user_id, word, status, attempts, correct_attempts, last_seen, created_at, updated_at)
      VALUES (
        ?,
        ?,
        ?,
        COALESCE((SELECT attempts FROM user_word_progress WHERE user_id = ? AND word = ?), 0) + 1,
        COALESCE((SELECT correct_attempts FROM user_word_progress WHERE user_id = ? AND word = ?), 0) + ?,
        ?,
        COALESCE((SELECT created_at FROM user_word_progress WHERE user_id = ? AND word = ?), ?),
        ?
      )
    ''', [
      userId, word, status, 
      userId, word, // for attempts lookup
      userId, word, isCorrect ? 1 : 0, // for correct_attempts lookup
      now, // last_seen
      userId, word, now, // for created_at lookup with fallback
      now // updated_at
    ]);

    // Update user statistics
    await _updateUserStatistics(userId);
  }

  // Mark word as mastered
  Future<void> markWordAsMastered(String userId, String word) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.execute('''
      INSERT OR REPLACE INTO user_word_progress 
      (user_id, word, status, attempts, correct_attempts, last_seen, created_at, updated_at)
      VALUES (
        ?,
        ?,
        'mastered',
        COALESCE((SELECT attempts FROM user_word_progress WHERE user_id = ? AND word = ?), 0),
        COALESCE((SELECT correct_attempts FROM user_word_progress WHERE user_id = ? AND word = ?), 0),
        ?,
        COALESCE((SELECT created_at FROM user_word_progress WHERE user_id = ? AND word = ?), ?),
        ?
      )
    ''', [
      userId, word,
      userId, word, // for attempts lookup
      userId, word, // for correct_attempts lookup
      now, // last_seen
      userId, word, now, // for created_at lookup
      now // updated_at
    ]);

    await _updateUserStatistics(userId);
  }

  // Bookmark methods
  Future<void> toggleBookmark(String userId, String word) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final existing = await db.query(
      'user_bookmarks',
      where: 'user_id = ? AND word = ?',
      whereArgs: [userId, word],
    );

    if (existing.isNotEmpty) {
      // Remove bookmark
      await db.delete(
        'user_bookmarks',
        where: 'user_id = ? AND word = ?',
        whereArgs: [userId, word],
      );
    } else {
      // Add bookmark
      await db.insert('user_bookmarks', {
        'user_id': userId,
        'word': word,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<bool> isWordBookmarked(String userId, String word) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.query(
      'user_bookmarks',
      where: 'user_id = ? AND word = ?',
      whereArgs: [userId, word],
    );
    return result.isNotEmpty;
  }

  Future<List<String>> getUserBookmarks(String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.query(
      'user_bookmarks',
      columns: ['word'],
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return result.map((row) => row['word'] as String).toList();
  }

  // NOTES METHODS
  Future<void> saveWordNote(String userId, String word, String note) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.execute('''
      INSERT OR REPLACE INTO user_word_notes 
      (user_id, word, note, created_at, updated_at)
      VALUES (
        ?,
        ?,
        ?,
        COALESCE((SELECT created_at FROM user_word_notes WHERE user_id = ? AND word = ?), ?),
        ?
      )
    ''', [
      userId, word, note,
      userId, word, now, // for created_at lookup
      now // updated_at
    ]);
    
    print("Note saved successfully for word: $word");
  }

  Future<String?> getWordNote(String userId, String word) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.query(
      'user_word_notes',
      columns: ['note'],
      where: 'user_id = ? AND word = ?',
      whereArgs: [userId, word],
    );
    
    if (result.isNotEmpty) {
      return result.first['note'] as String;
    }
    return null;
  }

  Future<void> deleteWordNote(String userId, String word) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    await db.delete(
      'user_word_notes',
      where: 'user_id = ? AND word = ?',
      whereArgs: [userId, word],
    );
  }

  Future<Map<String, String>> getAllUserNotes(String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.query(
      'user_word_notes',
      columns: ['word', 'note'],
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );
    
    Map<String, String> notes = {};
    for (var row in result) {
      notes[row['word'] as String] = row['note'] as String;
    }
    return notes;
  }

  // Get comprehensive word data
  Future<Map<String, dynamic>> getWordWithAllProgress(
    String userId, 
    String word
  ) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.rawQuery('''
      SELECT 
        w.word,
        w.meanings,
        w.setnumber,
        COALESCE(p.status, 'unseen') as status,
        COALESCE(p.attempts, 0) as attempts,
        COALESCE(p.correct_attempts, 0) as correct_attempts,
        p.last_seen,
        CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END as is_bookmarked,
        n.note as user_note
      FROM wordlist w
      LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
      LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
      LEFT JOIN user_word_notes n ON w.word = n.word AND n.user_id = ?
      WHERE w.word = ?
    ''', [userId, userId, userId, word]);

    if (result.isNotEmpty) {
      return Map<String, dynamic>.from(result.first);
    }
    return {};
  }

  // Statistics methods
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    // Get or create user statistics
    var result = await db.query(
      'user_statistics',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    if (result.isEmpty) {
      // Create initial statistics
      await db.insert('user_statistics', {
        'user_id': userId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      });
      
      result = await db.query(
        'user_statistics',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    }

    return Map<String, dynamic>.from(result.first);
  }

  Future<void> _updateUserStatistics(String userId) async {
    final db = await instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Calculate statistics from progress data
    final stats = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_words_seen,
        SUM(CASE WHEN status = 'mastered' THEN 1 ELSE 0 END) as words_mastered,
        SUM(attempts) as total_attempts,
        SUM(correct_attempts) as correct_attempts
      FROM user_word_progress 
      WHERE user_id = ?
    ''', [userId]);

    final statRow = stats.first;

    await db.execute('''
      INSERT OR REPLACE INTO user_statistics 
      (user_id, total_words_seen, words_mastered, total_attempts, correct_attempts, updated_at, created_at)
      VALUES (
        ?,
        ?,
        ?,
        ?,
        ?,
        ?,
        COALESCE((SELECT created_at FROM user_statistics WHERE user_id = ?), ?)
      )
    ''', [
      userId,
      statRow['total_words_seen'] ?? 0,
      statRow['words_mastered'] ?? 0,
      statRow['total_attempts'] ?? 0,
      statRow['correct_attempts'] ?? 0,
      now,
      userId,
      now,
    ]);
  }

  // Get progress counts for a set
  Future<Map<String, int>> getSetProgressCounts(int setNumber, String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total,
        SUM(CASE WHEN p.status = 'mastered' THEN 1 ELSE 0 END) as mastered,
        SUM(CASE WHEN p.status IS NULL OR p.status = 'unseen' THEN 1 ELSE 0 END) as unseen,
        SUM(CASE WHEN p.status = 'incorrect' THEN 1 ELSE 0 END) as incorrect,
        SUM(CASE WHEN b.word IS NOT NULL THEN 1 ELSE 0 END) as bookmarked
      FROM wordlist w
      LEFT JOIN user_word_progress p ON w.word = p.word AND p.user_id = ?
      LEFT JOIN user_bookmarks b ON w.word = b.word AND b.user_id = ?
      WHERE w.setnumber = ?
    ''', [userId, userId, setNumber]);

    final row = result.first;
    return {
      'total': row['total'] as int,
      'mastered': row['mastered'] as int,
      'unseen': row['unseen'] as int,
      'incorrect': row['incorrect'] as int,
      'bookmarked': row['bookmarked'] as int,
      'remaining': (row['total'] as int) - (row['mastered'] as int),
    };
  }

  // Reset user progress including notes
  Future<void> resetUserProgress(String userId) async {
    final db = await instance.database;
    
    // Ensure tables exist
    await _createProgressTables(db, 3);
    
    await db.delete('user_word_progress', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('user_bookmarks', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('user_statistics', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('user_word_notes', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}