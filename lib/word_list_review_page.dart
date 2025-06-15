import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';

class WordListReviewPage extends StatefulWidget {
  WordListReviewPage({
    super.key,
    required this.db,
    required this.setNumber,
    required this.currentIndex,
    required this.wordList,
  });
  
  WordDatabase db;
  int setNumber;
  int currentIndex;
  final List<Map<String, String>> wordList;

  @override
  State<WordListReviewPage> createState() => _WordListReviewPageState();
}

class _WordListReviewPageState extends State<WordListReviewPage> {
  final TTSService ttsService = TTSService();
  String? currentNote;
  bool isBookmarked = false;
  bool isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _loadWordData();
  }

  @override
  void dispose() {
    ttsService.stop();
    super.dispose();
  }

  Future<void> _loadWordData() async {
    if (!mounted) return;
    
    final wordData = widget.wordList[widget.currentIndex];
    final word = wordData["word"]!;
    
    setState(() {
      isLoading = true;
    });

    try {
      // Load note and bookmark in parallel
      final results = await Future.wait([
        ProgressService.getWordNote(word),
        ProgressService.isWordBookmarked(word),
      ]);
      
      if (mounted) {
        setState(() {
          currentNote = results[0] as String?;
          isBookmarked = results[1] as bool;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading word data: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleBookmark() async {
    if (!mounted) return;
    
    final wordData = widget.wordList[widget.currentIndex];
    final word = wordData["word"]!;
    
    final success = await ProgressService.toggleBookmark(word);
    if (success && mounted) {
      setState(() {
        isBookmarked = !isBookmarked;
      });
      _showMessage(isBookmarked ? 'Word bookmarked!' : 'Bookmark removed');
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    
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
    final wordData = widget.wordList[widget.currentIndex];
    
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Themecolor.white,
            size: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Word Review',
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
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
                // Progress Info
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Themecolor.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: Themecolor.white.withOpacity(0.2),
                      width: 1.w,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildProgressInfo(
                          "Word",
                          "${widget.currentIndex + 1} / ${widget.wordList.length}",
                          Icons.book,
                        ),
                      ),
                      Container(
                        width: 1.w,
                        height: 40.h,
                        margin: EdgeInsets.symmetric(horizontal: 8.w),
                        color: Themecolor.white.withOpacity(0.3),
                      ),
                      Expanded(
                        child: _buildProgressInfo(
                          "Set",
                          "Set ${widget.setNumber + 1}",
                          Icons.collections_bookmark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Content Section
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  
                  // Word Display Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.w),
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
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Word",
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Themecolor.greyText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                "${wordData["word"]}",
                                style: GoogleFonts.poppins(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ttsService.speak("${wordData["word"]}");
                          },
                          icon: Icon(Icons.volume_up, size: 16.sp),
                          label: Text(
                            "Pronounce",
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Themecolor.primaryColorPurple,
                            foregroundColor: Themecolor.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20.h),
                  
                  // Meanings Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.w),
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
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: Themecolor.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Icon(
                                Icons.book_outlined,
                                color: Themecolor.green,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              "Meanings",
                              style: GoogleFonts.poppins(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Color(0xffF8F9FA),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            "${wordData["meanings"]!.trim()}",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20.h),
                  
                  // Notes Card - Simplified Version
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.w),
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
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: Themecolor.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Icon(
                                Icons.note_outlined,
                                color: Themecolor.orange,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              "Personal Notes",
                              style: GoogleFonts.poppins(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => _showSimpleNoteDialog(),
                              icon: Icon(Icons.edit, size: 16.sp),
                              label: Text(
                                currentNote?.isNotEmpty == true ? 'Edit' : 'Add',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Themecolor.orange,
                                foregroundColor: Themecolor.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Color(0xffF8F9FA),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: isLoading
                              ? Center(
                                  child: SizedBox(
                                    width: 20.w,
                                    height: 20.h,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.w,
                                      color: Themecolor.orange,
                                    ),
                                  ),
                                )
                              : Text(
                                  currentNote?.isEmpty ?? true
                                      ? "Tap 'Add' to create your personal notes for this word..."
                                      : currentNote!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    color: currentNote?.isEmpty ?? true 
                                        ? Themecolor.greyText 
                                        : Colors.black87,
                                    fontStyle: currentNote?.isEmpty ?? true 
                                        ? FontStyle.italic 
                                        : FontStyle.normal,
                                    height: 1.5,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Quick Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggleBookmark,
                          icon: Icon(
                            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            size: 18.sp,
                          ),
                          label: Text(
                            isBookmarked ? "Bookmarked" : "Bookmark",
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isBookmarked 
                                ? Themecolor.green 
                                : Themecolor.primaryColorPurple,
                            side: BorderSide(
                              color: isBookmarked 
                                  ? Themecolor.green 
                                  : Themecolor.primaryColorPurple,
                              width: 1.w,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Practice mode coming soon!'),
                                backgroundColor: Themecolor.orange,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            );
                          },
                          icon: Icon(Icons.quiz_outlined, size: 18.sp),
                          label: Text(
                            "Practice",
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Themecolor.orange,
                            side: BorderSide(color: Themecolor.orange, width: 1.w),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Navigation
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Themecolor.white,
              border: Border(
                top: BorderSide(color: Themecolor.borderColor, width: 1.w),
              ),
            ),
            child: Row(
              children: [
                if (widget.currentIndex > 0)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          widget.currentIndex--;
                        });
                        _loadWordData();
                      },
                      icon: Icon(Icons.arrow_back, size: 18.sp),
                      label: Text(
                        "Previous",
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Themecolor.greyText,
                        side: BorderSide(color: Themecolor.greyText, width: 1.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                      ),
                    ),
                  ),
                
                if (widget.currentIndex > 0) SizedBox(width: 16.w),
                
                Expanded(
                  flex: widget.currentIndex == 0 ? 1 : 2,
                  child: ElevatedButton.icon(
                    onPressed: _navigateToNextWord,
                    icon: Icon(
                      widget.currentIndex + 1 < widget.wordList.length
                          ? Icons.arrow_forward
                          : Icons.check_circle,
                      size: 18.sp,
                    ),
                    label: Text(
                      widget.currentIndex + 1 < widget.wordList.length
                          ? "Next Word"
                          : "Finish Review",
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Themecolor.primaryColorPurple,
                      foregroundColor: Themecolor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Themecolor.white, size: 24.sp),
        SizedBox(height: 8.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.8),
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Simplified note dialog that creates a completely new screen
  void _showSimpleNoteDialog() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SimpleNoteEditPage(
          word: widget.wordList[widget.currentIndex]["word"]!,
          initialNote: currentNote ?? '',
          onNoteSaved: (String? newNote) {
            // Update the note when we come back
            if (mounted) {
              setState(() {
                currentNote = newNote;
              });
              if (newNote?.isNotEmpty == true) {
                _showMessage('Note saved successfully');
              } else {
                _showMessage('Note deleted');
              }
            }
          },
        ),
      ),
    );
  }

  void _navigateToNextWord() {
    if (widget.currentIndex + 1 < widget.wordList.length) {
      setState(() {
        widget.currentIndex++;
      });
      _loadWordData();
    } else {
      // Show completion dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Text(
              'Review Complete!',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Themecolor.green,
              ),
            ),
            content: Text(
              'You have reviewed all ${widget.wordList.length} words in this set.',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Themecolor.greyText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    widget.currentIndex = 0;
                  });
                  _loadWordData();
                },
                child: Text(
                  'Review Again',
                  style: GoogleFonts.poppins(
                    color: Themecolor.primaryColorPurple,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => MyApp(db: widget.db),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Themecolor.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Done',
                  style: GoogleFonts.poppins(color: Themecolor.white),
                ),
              ),
            ],
          );
        },
      );
    }
  }
}

// Separate page for note editing to avoid widget conflicts
class SimpleNoteEditPage extends StatefulWidget {
  final String word;
  final String initialNote;
  final Function(String?) onNoteSaved;

  const SimpleNoteEditPage({
    super.key,
    required this.word,
    required this.initialNote,
    required this.onNoteSaved,
  });

  @override
  State<SimpleNoteEditPage> createState() => _SimpleNoteEditPageState();
}

class _SimpleNoteEditPageState extends State<SimpleNoteEditPage> {
  late TextEditingController _noteController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (isSaving) return;
    
    setState(() {
      isSaving = true;
    });

    final noteText = _noteController.text.trim();
    bool success = false;

    try {
      if (noteText.isEmpty) {
        success = await ProgressService.deleteWordNote(widget.word);
      } else {
        success = await ProgressService.saveWordNote(widget.word, noteText);
      }

      if (success) {
        widget.onNoteSaved(noteText.isEmpty ? null : noteText);
        Navigator.pop(context);
      } else {
        _showMessage('Failed to save note', isError: true);
      }
    } catch (e) {
      _showMessage('Error saving note', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Themecolor.red : Themecolor.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        backgroundColor: Themecolor.orange,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Themecolor.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Note',
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        actions: [
          if (widget.initialNote.isNotEmpty)
            TextButton(
              onPressed: isSaving ? null : () async {
                _noteController.clear();
                await _saveNote();
              },
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(
                  color: Themecolor.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note for "${widget.word}"',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: TextField(
                controller: _noteController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'Add your personal notes, memory tricks, or examples...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Themecolor.greyText,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Themecolor.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Themecolor.orange, width: 2.w),
                  ),
                  contentPadding: EdgeInsets.all(16.w),
                ),
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: isSaving ? null : _saveNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Themecolor.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: isSaving
                    ? CircularProgressIndicator(color: Themecolor.white)
                    : Text(
                        'Save Note',
                        style: GoogleFonts.poppins(
                          color: Themecolor.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}