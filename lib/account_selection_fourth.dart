import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/account_selection_fifth.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';

class AccountSelectionFourthStage extends StatelessWidget {
  AccountSelectionFourthStage({
    super.key,
    required this.difficultyLevel,
    required this.wordlistType,
    required this.db,
    required this.setNumber,
  });
  
  String difficultyLevel;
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
              'Word Order',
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
                value: 4/5,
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
                  Icons.sort,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Choose Word Order",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Select how you want words to be presented",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Order Options
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                OrderSelectorWidget(
                  label: "Ascending Order",
                  description: "Start with easier words, progress to harder ones",
                  icon: Icons.trending_up,
                  color: Themecolor.green,
                  db: db,
                  difficultyLevel: difficultyLevel,
                  wordlistType: wordlistType,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                OrderSelectorWidget(
                  label: "Descending Order",
                  description: "Start with harder words, end with easier ones",
                  icon: Icons.trending_down,
                  color: Themecolor.red,
                  db: db,
                  difficultyLevel: difficultyLevel,
                  wordlistType: wordlistType,
                  setNumber: setNumber,
                ),
                SizedBox(height: 12.h),
                OrderSelectorWidget(
                  label: "Random",
                  description: "Mix up the word order for varied practice",
                  icon: Icons.shuffle,
                  color: Themecolor.orange,
                  db: db,
                  difficultyLevel: difficultyLevel,
                  wordlistType: wordlistType,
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

class OrderSelectorWidget extends StatelessWidget {
  OrderSelectorWidget({
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    super.key,
    required this.difficultyLevel,
    required this.wordlistType,
    required this.db,
    required this.setNumber,
  });
  
  String label;
  String description;
  IconData icon;
  Color color;
  String difficultyLevel;
  String wordlistType;
  WordDatabase db;
  int setNumber;
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AccountSelectionFifthStage(
              listOrder: label,
              difficultyLevel: difficultyLevel,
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
                  Text(
                    "$label List",
                    style: GoogleFonts.poppins(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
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
}