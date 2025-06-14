import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/word_list_review_page.dart';

class SelectSetPage extends StatelessWidget {
  const SelectSetPage({super.key, required this.db});
  final WordDatabase db;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Themecolor.white),
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        title: Text(
          'Word Sets Review',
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
                Icon(
                  Icons.library_books,
                  color: Themecolor.white,
                  size: 48.sp,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Browse Word Sets",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  "Review and study words from different collections",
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
              itemBuilder: (context, index) => WordSetReviewCard(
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

class WordSetReviewCard extends StatelessWidget {
  WordSetReviewCard({
    super.key,
    required this.number,
    required this.db,
  });

  final int number;
  final WordDatabase db;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: InkWell(
        onTap: () async {
          final wordList = await db.getWordsBySet(number + 1);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => WordListReviewPage(
                db: db,
                setNumber: number,
                currentIndex: 0,
                wordList: wordList,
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
              // Header Row
              Row(
                children: [
                  Container(
                    width: 60.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Themecolor.primaryColorPurple,
                          Themecolor.primaryColorPurpleSwatch,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Center(
                      child: Text(
                        "${number + 1}",
                        style: GoogleFonts.poppins(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Themecolor.white,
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
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Essential GRE vocabulary collection",
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: Themecolor.greyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Themecolor.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      "Review",
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Themecolor.green,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 20.h),
              
              // Progress Bar
              FutureBuilder<List<int>>(
                future: Future.wait([
                  db.getWordCountInSet(number + 1),
                  db.getFinishedWordsInSetCount(number + 1),
                ]),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Container(
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: Themecolor.borderColor,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    );
                  }
                  
                  final total = snapshot.data![0];
                  final completed = snapshot.data![1];
                  final progress = total > 0 ? completed / total : 0.0;
                  
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Progress",
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: Themecolor.greyText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "$completed / $total words",
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: Themecolor.greyText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: Themecolor.borderColor,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Themecolor.green,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              
              SizedBox(height: 20.h),
              
              // Statistics Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      "Total",
                      FutureBuilder<int>(
                        future: db.getWordCountInSet(number + 1),
                        builder: (context, snapshot) {
                          return Text(
                            "${snapshot.data ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Themecolor.primaryColorPurple,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Container(
                    width: 1.w,
                    height: 40.h,
                    color: Themecolor.borderColor,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      "Completed",
                      FutureBuilder<int>(
                        future: db.getFinishedWordsInSetCount(number + 1),
                        builder: (context, snapshot) {
                          return Text(
                            "${snapshot.data ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Themecolor.green,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Container(
                    width: 1.w,
                    height: 40.h,
                    color: Themecolor.borderColor,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      "Remaining",
                      FutureBuilder<int>(
                        future: db.getRemainingWordsInSetCount(number + 1),
                        builder: (context, snapshot) {
                          return Text(
                            "${snapshot.data ?? 0}",
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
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