import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/account_selection_third.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';

class AccountSelectionSecondStage extends StatefulWidget {
  AccountSelectionSecondStage({super.key, required this.db, required this.setNumber});
  WordDatabase db;
  int setNumber;
  
  @override
  State<AccountSelectionSecondStage> createState() => _AccountSelectionSecondStageState();
}

class _AccountSelectionSecondStageState extends State<AccountSelectionSecondStage> {
  Map<String, int> progressCounts = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgressCounts();
  }

  Future<void> _loadProgressCounts() async {
    final counts = await ProgressService.getSetProgressCounts(widget.setNumber + 1);
    setState(() {
      progressCounts = counts;
      isLoading = false;
    });
  }
  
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
                value: 2/4, // Changed from 2/5 to 2/4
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
                  "Select which words you want to practice from Set ${widget.setNumber + 1}",
                  style: GoogleFonts.poppins(
                    color: Themecolor.white.withOpacity(0.9),
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Progress Summary Card
          if (!isLoading)
            Container(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Themecolor.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Themecolor.primaryColorPurple.withOpacity(0.2),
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
                    "Your Progress in Set ${widget.setNumber + 1}",
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildProgressStat(
                          "Total",
                          "${progressCounts['total'] ?? 0}",
                          Themecolor.primaryColorPurple,
                        ),
                      ),
                      Expanded(
                        child: _buildProgressStat(
                          "Mastered",
                          "${progressCounts['mastered'] ?? 0}",
                          Themecolor.green,
                        ),
                      ),
                      Expanded(
                        child: _buildProgressStat(
                          "Remaining",
                          "${progressCounts['remaining'] ?? 0}",
                          Themecolor.orange,
                        ),
                      ),
                      Expanded(
                        child: _buildProgressStat(
                          "Bookmarked",
                          "${progressCounts['bookmarked'] ?? 0}",
                          Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          
          // Word List Options
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              children: [
                WordListSelectorWidget(
                  label: "All",
                  description: "Practice all words in the set",
                  icon: Icons.library_books,
                  count: progressCounts['total'] ?? 0,
                  isEnabled: (progressCounts['total'] ?? 0) > 0,
                  db: widget.db,
                  setNumber: widget.setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Known",
                  description: "Words you've already mastered",
                  icon: Icons.check_circle,
                  count: progressCounts['mastered'] ?? 0,
                  isEnabled: (progressCounts['mastered'] ?? 0) > 0,
                  db: widget.db,
                  setNumber: widget.setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Unknown",
                  description: "New words to learn",
                  icon: Icons.help_outline,
                  count: progressCounts['unseen'] ?? 0,
                  isEnabled: (progressCounts['unseen'] ?? 0) > 0,
                  db: widget.db,
                  setNumber: widget.setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Wrong",
                  description: "Words you've answered incorrectly",
                  icon: Icons.error_outline,
                  count: progressCounts['incorrect'] ?? 0,
                  isEnabled: (progressCounts['incorrect'] ?? 0) > 0,
                  db: widget.db,
                  setNumber: widget.setNumber,
                ),
                SizedBox(height: 12.h),
                WordListSelectorWidget(
                  label: "Bookmarked",
                  description: "Your saved favorite words",
                  icon: Icons.bookmark,
                  count: progressCounts['bookmarked'] ?? 0,
                  isEnabled: (progressCounts['bookmarked'] ?? 0) > 0,
                  db: widget.db,
                  setNumber: widget.setNumber,
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Themecolor.greyText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class WordListSelectorWidget extends StatelessWidget {
  WordListSelectorWidget({
    required this.label,
    required this.description,
    required this.icon,
    required this.count,
    required this.isEnabled,
    super.key,
    required this.db,
    required this.setNumber,
  });
  
  final String label;
  final String description;
  final IconData icon;
  final int count;
  final bool isEnabled;
  final WordDatabase db;
  final int setNumber;
  
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: InkWell(
        onTap: isEnabled ? () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AccountSelectionThirdStage(
                db: db,
                label: label,
                setNumber: setNumber,
              ),
            ),
          );
        } : null,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Themecolor.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isEnabled 
                  ? _getColorForLabel(label).withOpacity(0.3)
                  : Themecolor.borderColor,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "$label Wordlist",
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: isEnabled ? Colors.black87 : Themecolor.greyText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: _getColorForLabel(label).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            "$count words",
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: _getColorForLabel(label),
                            ),
                          ),
                        ),
                      ],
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
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_ios,
                color: isEnabled ? Themecolor.greyText : Themecolor.borderColor,
                size: 16.sp,
              ),
            ],
          ),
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