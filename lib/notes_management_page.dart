import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';

class NotesManagementPage extends StatefulWidget {
  const NotesManagementPage({super.key});

  @override
  State<NotesManagementPage> createState() => _NotesManagementPageState();
}

class _NotesManagementPageState extends State<NotesManagementPage> {
  final TTSService ttsService = TTSService();
  final TextEditingController _searchController = TextEditingController();
  Map<String, String> allNotes = {};
  Map<String, String> filteredNotes = {};
  bool isLoading = true;
  bool _isDisposed = false; // Add disposal tracking

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _isDisposed = true; // Mark as disposed
    _searchController.dispose();
    ttsService.stop();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    if (_isDisposed) return; // Check if disposed
    
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final notes = await ProgressService.getAllUserNotes();
      if (mounted && !_isDisposed) {
        setState(() {
          allNotes = notes;
          filteredNotes = notes;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading notes: $e');
      if (mounted && !_isDisposed) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _filterNotes(String query) {
    if (_isDisposed) return;
    
    if (mounted) {
      setState(() {
        if (query.isEmpty) {
          filteredNotes = allNotes;
        } else {
          filteredNotes = Map.fromEntries(
            allNotes.entries.where((entry) =>
                entry.key.toLowerCase().contains(query.toLowerCase()) ||
                entry.value.toLowerCase().contains(query.toLowerCase())),
          );
        }
      });
    }
  }

  Future<void> _editNote(String word, String currentNote) async {
    if (_isDisposed) return;
    
    final TextEditingController noteController = TextEditingController(text: currentNote);
    
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Edit Note for "$word"',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.orange,
            ),
          ),
          content: Container(
            width: double.maxFinite,
            child: TextField(
              controller: noteController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Edit your note...',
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
                  borderSide: BorderSide(
                    color: Themecolor.orange,
                    width: 2.w,
                  ),
                ),
                contentPadding: EdgeInsets.all(16.w),
              ),
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.black87,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                noteController.dispose();
                Navigator.pop(dialogContext);
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Themecolor.greyText,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                noteController.dispose();
                Navigator.pop(dialogContext, '');
              },
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(
                  color: Themecolor.red,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final noteText = noteController.text.trim();
                noteController.dispose();
                Navigator.pop(dialogContext, noteText);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Themecolor.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Save',
                style: GoogleFonts.poppins(
                  color: Themecolor.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result != null && mounted && !_isDisposed) {
      try {
        bool success = false;
        
        if (result.isEmpty) {
          // Delete note
          success = await ProgressService.deleteWordNote(word);
          if (success) {
            setState(() {
              allNotes.remove(word);
              filteredNotes.remove(word);
            });
            _showMessage('Note deleted');
          }
        } else {
          // Update note
          success = await ProgressService.saveWordNote(word, result);
          if (success) {
            setState(() {
              allNotes[word] = result;
              if (filteredNotes.containsKey(word)) {
                filteredNotes[word] = result;
              }
            });
            _showMessage('Note updated');
          }
        }
        
        if (!success) {
          _showMessage('Failed to update note', isError: true);
        }
      } catch (e) {
        print('Error updating note: $e');
        _showMessage('Error updating note', isError: true);
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted || _isDisposed) return;
    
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
          'My Notes',
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!isLoading && allNotes.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.refresh,
                color: Themecolor.white,
                size: 24.sp,
              ),
              onPressed: _loadNotes,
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
                  Icons.note_alt,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Your Personal Notes",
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
                      ? "Loading your notes..."
                      : "${allNotes.length} words with personal notes",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Search Bar
          if (!isLoading && allNotes.isNotEmpty)
            Container(
              padding: EdgeInsets.all(16.w),
              child: TextField(
                controller: _searchController,
                onChanged: _filterNotes,
                decoration: InputDecoration(
                  hintText: 'Search notes or words...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Themecolor.greyText,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Themecolor.greyText,
                    size: 24.sp,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: Themecolor.greyText,
                            size: 20.sp,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _filterNotes('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Color(0xffF8F9FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Themecolor.borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Themecolor.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: Themecolor.primaryColorPurple,
                      width: 2.w,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                ),
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.black87,
                ),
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
                          'Loading notes...',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            color: Themecolor.greyText,
                          ),
                        ),
                      ],
                    ),
                  )
                : allNotes.isEmpty
                    ? _buildEmptyState()
                    : filteredNotes.isEmpty
                        ? _buildNoResultsState()
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemCount: filteredNotes.length,
                            itemBuilder: (context, index) {
                              final entry = filteredNotes.entries.elementAt(index);
                              return NoteCard(
                                word: entry.key,
                                note: entry.value,
                                onEdit: () => _editNote(entry.key, entry.value),
                                onPronounce: () => ttsService.speak(entry.key),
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
                color: Themecolor.orange.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.note_add,
                size: 60.sp,
                color: Themecolor.orange.withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'No Notes Yet',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Start reviewing words and add personal notes to help remember them better!',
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
                Icons.book,
                size: 18.sp,
              ),
              label: Text(
                'Review Words',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Themecolor.orange,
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

  Widget _buildNoResultsState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 60.sp,
              color: Themecolor.greyText.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              'No Results Found',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Try searching with different keywords',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Themecolor.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.word,
    required this.note,
    required this.onEdit,
    required this.onPronounce,
  });

  final String word;
  final String note;
  final VoidCallback onEdit;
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
          color: Themecolor.orange.withOpacity(0.3),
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
                child: Text(
                  word,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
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
                    onPressed: onEdit,
                    icon: Icon(
                      Icons.edit,
                      color: Themecolor.orange,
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
          
          // Note content
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Themecolor.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Themecolor.orange.withOpacity(0.2),
                width: 1.w,
              ),
            ),
            child: Text(
              note,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}