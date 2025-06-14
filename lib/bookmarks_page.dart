import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  final TTSService ttsService = TTSService();
  List<String> bookmarkedWords = [];
  Map<String, Map<String, dynamic>> wordsData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  @override
  void dispose() {
    ttsService.stop();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Get bookmarked words
      final bookmarks = await ProgressService.getUserBookmarks();
      
      // Get detailed data for each bookmarked word
      Map<String, Map<String, dynamic>> wordDetails = {};
      for (String word in bookmarks) {
        final wordData = await ProgressService.getWordWithAllProgress(word);
        if (wordData.isNotEmpty) {
          wordDetails[word] = wordData;
        }
      }

      setState(() {
        bookmarkedWords = bookmarks;
        wordsData = wordDetails;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading bookmarks: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _removeBookmark(String word) async {
    final success = await ProgressService.toggleBookmark(word);
    if (success) {
      setState(() {
        bookmarkedWords.remove(word);
        wordsData.remove(word);
      });
      _showMessage('Bookmark removed');
    } else {
      _showMessage('Failed to remove bookmark', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Themecolor.red : Themecolor.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Themecolor.white),
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        title: Text(
          'Bookmarked Words',
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!isLoading && bookmarkedWords.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.refresh,
                color: Themecolor.white,
                size: 24.sp,
              ),
              onPressed: _loadBookmarks,
            ),
        ],
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Themecolor.primaryColorPurple,
                  Themecolor.primaryColorPurpleSwatch,
                ],
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.bookmark,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Your Bookmarks",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  isLoading 
                      ? "Loading your saved words..."
                      : "${bookmarkedWords.length} words saved for review",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: Themecolor.primaryColorPurple,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Loading bookmarks...',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            color: Themecolor.greyText,
                          ),
                        ),
                      ],
                    ),
                  )
                : bookmarkedWords.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: EdgeInsets.all(16.w),
                        itemCount: bookmarkedWords.length,
                        itemBuilder: (context, index) {
                          final word = bookmarkedWords[index];
                          final wordData = wordsData[word];
                          return BookmarkWordCard(
                            word: word,
                            wordData: wordData,
                            onRemoveBookmark: () => _removeBookmark(word),
                            onPronounce: () => ttsService.speak(word),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                color: Themecolor.primaryColorPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bookmark_border,
                size: 60.sp,
                color: Themecolor.primaryColorPurple.withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'No Bookmarks Yet',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Start practicing words and bookmark the ones you want to review later!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Themecolor.greyText,
                height: 1.5,
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.quiz,
                size: 18.sp,
              ),
              label: Text(
                'Start Practicing',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Themecolor.primaryColorPurple,
                foregroundColor: Themecolor.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 12.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookmarkWordCard extends StatelessWidget {
  const BookmarkWordCard({
    super.key,
    required this.word,
    required this.wordData,
    required this.onRemoveBookmark,
    required this.onPronounce,
  });

  final String word;
  final Map<String, dynamic>? wordData;
  final VoidCallback onRemoveBookmark;
  final VoidCallback onPronounce;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Themecolor.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Themecolor.borderColor,
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with word and actions
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word,
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (wordData != null)
                      SizedBox(height: 4.h),
                    if (wordData != null)
                      Text(
                        'Set ${wordData!['setnumber']} • ${_getStatusText(wordData!['status'])}',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: Themecolor.greyText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: onPronounce,
                    icon: Icon(
                      Icons.volume_up,
                      color: Themecolor.primaryColorPurple,
                      size: 20.sp,
                    ),
                    padding: EdgeInsets.all(8.w),
                    constraints: BoxConstraints(
                      minWidth: 36.w,
                      minHeight: 36.h,
                    ),
                  ),
                  IconButton(
                    onPressed: onRemoveBookmark,
                    icon: Icon(
                      Icons.bookmark_remove,
                      color: Themecolor.red,
                      size: 20.sp,
                    ),
                    padding: EdgeInsets.all(8.w),
                    constraints: BoxConstraints(
                      minWidth: 36.w,
                      minHeight: 36.h,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          // Meanings
          if (wordData != null && wordData!['meanings'] != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Color(0xffF8F9FA),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                wordData!['meanings'],
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ),
          
          // Notes if available
          if (wordData != null && wordData!['user_note'] != null)
            Column(
              children: [
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Themecolor.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: Themecolor.orange.withOpacity(0.3),
                      width: 1.w,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.note,
                            color: Themecolor.orange,
                            size: 16.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Your Note:',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Themecolor.orange,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        wordData!['user_note'],
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          
          // Progress stats
          if (wordData != null)
            Column(
              children: [
                SizedBox(height: 12.h),
                Row(
                  children: [
                    _buildProgressChip(
                      'Attempts: ${wordData!['attempts'] ?? 0}',
                      Themecolor.primaryColorPurple,
                    ),
                    SizedBox(width: 8.w),
                    _buildProgressChip(
                      'Correct: ${wordData!['correct_attempts'] ?? 0}',
                      Themecolor.green,
                    ),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(wordData!['status']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        _getStatusText(wordData!['status']),
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(wordData!['status']),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProgressChip(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 4.h,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _getStatusText(String? status) {
    switch (status?.toLowerCase()) {
      case 'mastered':
        return 'Mastered';
      case 'correct':
        return 'Correct';
      case 'incorrect':
        return 'Needs Practice';
      case 'skipped':
        return 'Skipped';
      default:
        return 'New';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'mastered':
        return Themecolor.green;
      case 'correct':
        return Themecolor.green;
      case 'incorrect':
        return Themecolor.red;
      case 'skipped':
        return Themecolor.orange;
      default:
        return Themecolor.greyText;
    }
  }
}