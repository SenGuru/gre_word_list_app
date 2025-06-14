import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/word_list_practice_page.dart';

class AccountSelectionFifthStage extends StatelessWidget {
  AccountSelectionFifthStage({
    super.key,
    required this.listOrder,
    required this.wordlistType,
    required this.db,
    required this.setNumber,
  });
  
  String listOrder;
  String wordlistType;
  WordDatabase db;
  int setNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Themecolor.white),
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        title: Column(
          children: [
            Text(
              'Ready to Start!',
              style: GoogleFonts.poppins(
                color: Themecolor.white,
                fontWeight: FontWeight.w600,
                fontSize: 18.sp,
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: 200.w,
              child: LinearProgressIndicator(
                backgroundColor: Colors.white.withOpacity(0.3),
                color: Themecolor.orange,
                value: 4/4, // Changed from 5/5 to 4/4
                borderRadius: BorderRadius.circular(10.r),
                minHeight: 4.h,
              ),
            ),
          ],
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
                Container(
                  width: 80.w,
                  height: 80.h,
                  decoration: BoxDecoration(
                    color: Themecolor.green.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Themecolor.green,
                    size: 48.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  "Setup Complete!",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 28.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Your practice session is ready to begin",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 16.sp,
                  ),
                  textAlign: TextAlign.center,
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
                  
                  // Success Animation/Image Placeholder
                  Container(
                    width: 200.w,
                    height: 200.h,
                    decoration: BoxDecoration(
                      color: Themecolor.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Icon(
                      Icons.school,
                      size: 100.sp,
                      color: Themecolor.green,
                    ),
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Summary Card
                  Container(
                    width: double.infinity,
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
                        Text(
                          "Your Practice Session",
                          style: GoogleFonts.poppins(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        
                        _buildSummaryItem(
                          "Word Set",
                          "Set ${setNumber + 1}",
                          Icons.book,
                          Themecolor.primaryColorPurple,
                        ),
                        SizedBox(height: 12.h),
                        _buildSummaryItem(
                          "Word Type",
                          wordlistType,
                          Icons.filter_list,
                          Themecolor.orange,
                        ),
                        SizedBox(height: 12.h),
                        _buildSummaryItem(
                          "Order",
                          listOrder,
                          Icons.sort,
                          Themecolor.green,
                        ),
                        
                        SizedBox(height: 16.h),
                        
                        FutureBuilder<int>(
                          future: db.getWordCountInSet(setNumber + 1),
                          builder: (context, snapshot) {
                            return Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: Themecolor.primaryColorPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    "${snapshot.data ?? 0}",
                                    style: GoogleFonts.poppins(
                                      fontSize: 32.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Themecolor.primaryColorPurple,
                                    ),
                                  ),
                                  Text(
                                    "Words Ready to Practice",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      color: Themecolor.greyText,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Tips Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Themecolor.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16.r),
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
                              Icons.lightbulb,
                              color: Themecolor.orange,
                              size: 24.sp,
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              "Quick Tips",
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Themecolor.orange,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          "• Take your time to understand each word\n• Use the audio pronunciation feature\n• Don't worry about mistakes - they help you learn!",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            color: Themecolor.greyText,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Action Buttons
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Themecolor.white,
              border: Border(
                top: BorderSide(
                  color: Themecolor.borderColor,
                  width: 1.w,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => MyApp(db: db),
                        ),
                        (route) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: Themecolor.greyText,
                        width: 1.w,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Themecolor.greyText,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () async {
                      final wordList = await _getWordListBasedOnSelection();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => WordListPracticePage(
                            db: db,
                            currentIndex: 0,
                            wordList: wordList,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Themecolor.primaryColorPurple,
                      foregroundColor: Themecolor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_arrow,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          "Start Practice",
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  Future<List<Map<String, String>>> _getWordListBasedOnSelection() async {
    List<Map<String, String>> wordList = [];
    
    // Get words based on type
    switch (wordlistType.toLowerCase()) {
      case 'all':
        wordList = await db.getWordsBySet(setNumber + 1);
        break;
      case 'known':
      case 'unknown':
      case 'wrong':
      case 'bookmarked':
        // For now, fallback to all words since progress service integration
        // would require more complex filtering
        wordList = await db.getWordsBySet(setNumber + 1);
        break;
      default:
        wordList = await db.getWordsBySet(setNumber + 1);
    }
    
    // Apply ordering
    switch (listOrder.toLowerCase()) {
      case 'random':
        wordList.shuffle();
        break;
      case 'alphabetical':
        wordList.sort((a, b) => a['word']!.compareTo(b['word']!));
        break;
      case 'sequential':
      default:
        // Keep original order
        break;
    }
    
    return wordList;
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            color: color,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Themecolor.greyText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}