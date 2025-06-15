import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/auth_service.dart';

class ProgressService {
  static final WordDatabase _db = WordDatabase.instance;

  // Get current user ID helper
  static Future<String?> _getCurrentUserId() async {
    try {
      final user = await AuthService.getCurrentUser();
      return user?['id'];
    } catch (e) {
      print('Error getting current user ID: $e');
      return null;
    }
  }

  // Record when user attempts a word
  static Future<bool> recordWordAttempt({
    required String word,
    required bool isCorrect,
    String? customStatus,
  }) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for recording word attempt');
        return false;
      }

      await _db.recordWordAttempt(userId, word, isCorrect, newStatus: customStatus);
      print('Word attempt recorded successfully for: $word');
      return true;
    } catch (e) {
      print('Error recording word attempt: $e');
      return false;
    }
  }

  // Mark word as mastered (for skip or correct answers)
  static Future<bool> markWordAsMastered(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for marking word as mastered');
        return false;
      }

      await _db.markWordAsMastered(userId, word);
      print('Word marked as mastered: $word');
      return true;
    } catch (e) {
      print('Error marking word as mastered: $e');
      return false;
    }
  }

  // Toggle bookmark status
  static Future<bool> toggleBookmark(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for toggling bookmark');
        return false;
      }

      await _db.toggleBookmark(userId, word);
      print('Bookmark toggled successfully for: $word');
      return true;
    } catch (e) {
      print('Error toggling bookmark: $e');
      return false;
    }
  }

  // Check if word is bookmarked
  static Future<bool> isWordBookmarked(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for checking bookmark status');
        return false;
      }

      return await _db.isWordBookmarked(userId, word);
    } catch (e) {
      print('Error checking bookmark status: $e');
      return false;
    }
  }

  // Get words by set with progress
  static Future<List<Map<String, dynamic>>> getWordsBySetWithProgress(int setNumber) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting words with progress');
        return [];
      }

      return await _db.getWordsBySetWithProgress(setNumber, userId);
    } catch (e) {
      print('Error getting words with progress: $e');
      return [];
    }
  }

  // Get filtered words based on learning status
  static Future<List<Map<String, dynamic>>> getFilteredWords(
    int setNumber, 
    String filter
  ) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for filtering words');
        return [];
      }

      print('Filtering words for user $userId, set $setNumber, filter: $filter');
      
      final filteredWords = await _db.getFilteredWords(setNumber, userId, filter);
      
      print('Filtered words result: ${filteredWords.length} words found');
      
      return filteredWords;
    } catch (e) {
      print('Error getting filtered words: $e');
      return [];
    }
  }

  // Get user's overall statistics
  static Future<Map<String, dynamic>> getUserStatistics() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting statistics');
        return {};
      }

      return await _db.getUserStatistics(userId);
    } catch (e) {
      print('Error getting user statistics: $e');
      return {};
    }
  }

  // Get progress counts for a specific set
  static Future<Map<String, int>> getSetProgressCounts(int setNumber) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        // Return default counts if no user
        final totalWords = await _db.getWordCountInSet(setNumber);
        return {
          'total': totalWords,
          'mastered': 0,
          'unseen': totalWords,
          'incorrect': 0,
          'bookmarked': 0,
          'remaining': totalWords,
        };
      }

      return await _db.getSetProgressCounts(setNumber, userId);
    } catch (e) {
      print('Error getting set progress counts: $e');
      return {
        'total': 0,
        'mastered': 0,
        'unseen': 0,
        'incorrect': 0,
        'bookmarked': 0,
        'remaining': 0,
      };
    }
  }

  // Get user's bookmarked words
  static Future<List<String>> getUserBookmarks() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting bookmarks');
        return [];
      }

      return await _db.getUserBookmarks(userId);
    } catch (e) {
      print('Error getting user bookmarks: $e');
      return [];
    }
  }

  // NOTES METHODS - Fixed version
  static Future<bool> saveWordNote(String word, String note) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for saving note');
        return false;
      }

      if (note.trim().isEmpty) {
        print('Empty note provided, deleting instead');
        return await deleteWordNote(word);
      }

      await _db.saveWordNote(userId, word, note.trim());
      print('Note saved successfully for word: $word');
      return true;
    } catch (e) {
      print('Error saving word note: $e');
      return false;
    }
  }

  static Future<String?> getWordNote(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting note');
        return null;
      }

      final note = await _db.getWordNote(userId, word);
      return note;
    } catch (e) {
      print('Error getting word note: $e');
      return null;
    }
  }

  static Future<bool> deleteWordNote(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for deleting note');
        return false;
      }

      await _db.deleteWordNote(userId, word);
      print('Note deleted successfully for word: $word');
      return true;
    } catch (e) {
      print('Error deleting word note: $e');
      return false;
    }
  }

  static Future<Map<String, String>> getAllUserNotes() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting all notes');
        return {};
      }

      final notes = await _db.getAllUserNotes(userId);
      print('Retrieved ${notes.length} notes for current user');
      return notes;
    } catch (e) {
      print('Error getting all user notes: $e');
      return {};
    }
  }

  // Get comprehensive word data including progress, bookmarks, and notes
  static Future<Map<String, dynamic>> getWordWithAllProgress(String word) async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting word with all progress');
        return {};
      }

      return await _db.getWordWithAllProgress(userId, word);
    } catch (e) {
      print('Error getting word with all progress: $e');
      return {};
    }
  }

  // Reset all user progress including notes
  static Future<bool> resetUserProgress() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for resetting progress');
        return false;
      }

      await _db.resetUserProgress(userId);
      print('User progress reset successfully');
      return true;
    } catch (e) {
      print('Error resetting user progress: $e');
      return false;
    }
  }

  // Calculate learning accuracy
  static Future<double> getLearningAccuracy() async {
    try {
      final stats = await getUserStatistics();
      final totalAttempts = stats['total_attempts'] ?? 0;
      final correctAttempts = stats['correct_attempts'] ?? 0;
      
      if (totalAttempts == 0) return 0.0;
      return (correctAttempts / totalAttempts * 100);
    } catch (e) {
      print('Error calculating learning accuracy: $e');
      return 0.0;
    }
  }

  // Get study streak
  static Future<int> getStudyStreak() async {
    try {
      final stats = await getUserStatistics();
      return stats['study_streak'] ?? 0;
    } catch (e) {
      print('Error getting study streak: $e');
      return 0;
    }
  }

  // Get words mastered today
  static Future<int> getWordsMasteredToday() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for getting words mastered today');
        return 0;
      }

      final db = await _db.database;
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day).millisecondsSinceEpoch;
      final endOfDay = startOfDay + (24 * 60 * 60 * 1000) - 1;

      final result = await db.rawQuery('''
        SELECT COUNT(*) as count 
        FROM user_word_progress 
        WHERE user_id = ? 
        AND status = 'mastered' 
        AND updated_at BETWEEN ? AND ?
      ''', [userId, startOfDay, endOfDay]);

      return result.first['count'] as int;
    } catch (e) {
      print('Error getting words mastered today: $e');
      return 0;
    }
  }

  // Export user progress data with notes
  static Future<Map<String, dynamic>> exportUserData() async {
    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        print('No user logged in for exporting data');
        return {};
      }

      final stats = await getUserStatistics();
      final bookmarks = await getUserBookmarks();
      final notes = await getAllUserNotes();
      
      // Get all user progress
      final db = await _db.database;
      final progressData = await db.query(
        'user_word_progress',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      return {
        'user_id': userId,
        'export_date': DateTime.now().toIso8601String(),
        'statistics': stats,
        'bookmarks': bookmarks,
        'notes': notes,
        'progress_data': progressData,
      };
    } catch (e) {
      print('Error exporting user data: $e');
      return {};
    }
  }
}