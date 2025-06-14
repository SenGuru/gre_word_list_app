import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/account_selection_fourth.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';

class AccountSelectionThirdStage extends StatelessWidget {
  AccountSelectionThirdStage({
    super.key,
    required this.label,
    required this.db,
    required this.setNumber,
  });
  
  String label;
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
              'Difficulty Level',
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
                value: 3/5,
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
                  Icons.trending_up,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Select Difficulty Level",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Choose the challenge level for your practice",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Difficulty Options
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                DifficultySelectorWidget(
                  label: "Hard",
                  description: "Challenging words for advanced learners",
                  icon: Icons.whatshot,
                  color: Themecolor.red,
                  wordlistType: label,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                DifficultySelectorWidget(
                  label: "Moderate",
                  description: "Balanced difficulty for steady progress",
                  icon: Icons.speed,
                  color: Themecolor.orange,
                  wordlistType: label,
                  db: db,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                DifficultySelectorWidget(
                  label: "Easy",
                  description: "Beginner-friendly words to build confidence",
                  icon: Icons.lightbulb_outline,
                  color: Themecolor.green,
                  wordlistType: label,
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

class DifficultySelectorWidget extends StatelessWidget {
  DifficultySelectorWidget({
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    super.key,
    required this.wordlistType,
    required this.db,
    required this.setNumber,
  });
  
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final String wordlistType;
  final WordDatabase db;
  final int setNumber;
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => AccountSelectionFourthStage(
              difficultyLevel: label,
              wordlistType: wordlistType,
              db: db,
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
            color: color.withOpacity(0.3),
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
              width: 60.w,
              height: 60.h,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28.sp,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "$label Words",
                        style: GoogleFonts.poppins(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      _buildDifficultyIndicator(),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: Themecolor.greyText,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDifficultyIndicator() {
    int stars = label == "Easy" ? 1 : label == "Moderate" ? 2 : 3;
    return Row(
      children: List.generate(3, (index) {
        return Icon(
          index < stars ? Icons.star : Icons.star_border,
          color: color,
          size: 16.sp,
        );
      }),
    );
  }
}