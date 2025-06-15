import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/account_selection_second.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';

class AccountSelectionFirstStage extends StatelessWidget {
  const AccountSelectionFirstStage({super.key, required this.db});
  final WordDatabase db;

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
              'Word Set Selection',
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
                value: 1/4, // Changed from 1/5 to 1/4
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
                  Icons.quiz,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Choose Your Word Set",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Select a word set to begin your practice session",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Word Sets List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: 10,
              itemBuilder: (context, index) => WordSetCard(
                number: index,
                db: db,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WordSetCard extends StatelessWidget {
  WordSetCard({
    super.key,
    required this.number,
    required this.db,
  });

  final int number;
  final WordDatabase db;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AccountSelectionSecondStage(
                db: db,
                setNumber: number,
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
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 50.w,
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: Themecolor.primaryColorPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Text(
                        "${number + 1}",
                        style: GoogleFonts.poppins(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Themecolor.primaryColorPurple,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Word Set ${number + 1}",
                          style: GoogleFonts.poppins(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Essential GRE vocabulary collection",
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
              
              SizedBox(height: 16.h),
              
              Container(
                height: 1.h,
                color: Themecolor.borderColor,
                margin: EdgeInsets.symmetric(horizontal: 8.w),
              ),
              
              SizedBox(height: 16.h),
              
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      "Total",
                      FutureBuilder<int>(
                        future: db.getWordCountInSet(number + 1),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Text(
                              "...",
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            );
                          }
                          return Text(
                            "${snapshot.data ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      "Completed",
                      FutureBuilder<Map<String, int>>(
                        future: ProgressService.getSetProgressCounts(number + 1),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Text(
                              "...",
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Themecolor.green,
                              ),
                            );
                          }
                          final counts = snapshot.data ?? {};
                          return Text(
                            "${counts['mastered'] ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Themecolor.green,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      "Remaining",
                      FutureBuilder<Map<String, int>>(
                        future: ProgressService.getSetProgressCounts(number + 1),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Text(
                              "...",
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Themecolor.orange,
                              ),
                            );
                          }
                          final counts = snapshot.data ?? {};
                          return Text(
                            "${counts['remaining'] ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Themecolor.orange,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, Widget valueWidget) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Themecolor.greyText,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        valueWidget,
      ],
    );
  }
}