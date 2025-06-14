import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/account_selection_third.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';

class AccountSelectionSecondStage extends StatelessWidget {
  AccountSelectionSecondStage({super.key, required this.db, required this.setNumber});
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
              'Word List Type',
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
                value: 2/5,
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
                Icon(
                  Icons.filter_list,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Choose Word List Type",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Select which words you want to practice",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Word List Options
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                WordListSelectorWidget(
                  label: "All",
                  description: "Practice all words in the set",
                  icon: Icons.library_books,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Known",
                  description: "Words you've already mastered",
                  icon: Icons.check_circle,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Unknown",
                  description: "New words to learn",
                  icon: Icons.help_outline,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Wrong",
                  description: "Words you've answered incorrectly",
                  icon: Icons.error_outline,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Bookmarked",
                  description: "Your saved favorite words",
                  icon: Icons.bookmark,
                  db: db,
                  setNumber: setNumber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WordListSelectorWidget extends StatelessWidget {
  WordListSelectorWidget({
    required this.label,
    required this.description,
    required this.icon,
    super.key,
    required this.db,
    required this.setNumber,
  });
  
  final String label;
  final String description;
  final IconData icon;
  final WordDatabase db;
  final int setNumber;
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AccountSelectionThirdStage(
              db: db,
              label: label,
              setNumber: setNumber,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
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
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.h,
              decoration: BoxDecoration(
                color: _getColorForLabel(label).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                icon,
                color: _getColorForLabel(label),
                size: 24.sp,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$label Wordlist",
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: Themecolor.greyText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Themecolor.greyText,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getColorForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'all':
        return Themecolor.primaryColorPurple;
      case 'known':
        return Themecolor.green;
      case 'unknown':
        return Themecolor.orange;
      case 'wrong':
        return Themecolor.red;
      case 'bookmarked':
        return Colors.amber;
      default:
        return Themecolor.primaryColorPurple;
    }
  }
}