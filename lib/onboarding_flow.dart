import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/themecolor.dart';

class OnboardingFlow extends StatefulWidget {
  final WordDatabase db;
  
  const OnboardingFlow({super.key, required this.db});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  PageController pageController = PageController();
  int currentPage = 0;
  
  // Onboarding data
  String selectedGoal = '';
  String selectedTimeframe = '';
  String selectedDifficulty = '';
  int dailyGoal = 10;
  bool enableNotifications = true;
  
  final List<Map<String, dynamic>> pages = [
    {
      'title': 'Welcome to GRE Word Master!',
      'subtitle': 'Your journey to vocabulary mastery starts here',
      'icon': Icons.school,
      'color': Colors.blue,
    },
    {
      'title': 'Smart Learning System',
      'subtitle': 'Our spaced repetition algorithm adapts to your learning pace',
      'icon': Icons.psychology,
      'color': Colors.purple,
    },
    {
      'title': 'Track Your Progress',
      'subtitle': 'Monitor your improvement with detailed analytics and insights',
      'icon': Icons.trending_up,
      'color': Colors.green,
    },
    {
      'title': 'Practice Anywhere',
      'subtitle': 'Learn offline, sync online, and never lose your progress',
      'icon': Icons.cloud_sync,
      'color': Colors.orange,
    },
  ];

  final int totalPages = 8; // 4 welcome + 4 setup pages

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.primaryColorPurple,
      body: Column(
        children: [
          // Progress indicator
          SafeArea(
            child: Container(
              padding: EdgeInsets.all(24.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Step ${currentPage + 1} of $totalPages',
                    style: GoogleFonts.poppins(
                      color: Themecolor.white.withOpacity(0.8),
                      fontSize: 14.sp,
                    ),
                  ),
                  if (currentPage < pages.length - 1)
                    TextButton(
                      onPressed: () {
                        _skipToSetup();
                      },
                      child: Text(
                        'Skip',
                        style: GoogleFonts.poppins(
                          color: Themecolor.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Progress bar
          Container(
            margin: EdgeInsets.symmetric(horizontal: 24.w),
            height: 4.h,
            decoration: BoxDecoration(
              color: Themecolor.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (currentPage + 1) / totalPages,
              child: Container(
                decoration: BoxDecoration(
                  color: Themecolor.white,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
          ),
          
          // Content
          Expanded(
            child: PageView(
              controller: pageController,
              onPageChanged: (page) {
                setState(() {
                  currentPage = page;
                });
              },
              children: [
                // Welcome pages
                ...pages.map((page) => _buildWelcomePage(
                  page['title'],
                  page['subtitle'],
                  page['icon'],
                )).toList(),
                // Setup pages
                _buildGoalSelectionPage(),
                _buildTimeframePage(),
                _buildDifficultyPage(),
                _buildCompletionPage(),
              ],
            ),
          ),
          
          // Bottom navigation
          Container(
            padding: EdgeInsets.all(24.w),
            child: Row(
              children: [
                if (currentPage > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        pageController.previousPage(
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Themecolor.white,
                        side: BorderSide(color: Themecolor.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                      ),
                      child: Text(
                        'Back',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (currentPage > 0) SizedBox(width: 16.w),
                Expanded(
                  flex: currentPage == 0 ? 1 : 2,
                  child: ElevatedButton(
                    onPressed: _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Themecolor.white,
                      foregroundColor: Themecolor.primaryColorPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                    child: Text(
                      _getNextButtonText(),
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildWelcomePage(String title, String subtitle, IconData icon) {
    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            height: 120.h,
            decoration: BoxDecoration(
              color: Themecolor.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 60.sp,
              color: Themecolor.white,
            ),
          ),
          SizedBox(height: 40.h),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              color: Themecolor.white.withOpacity(0.9),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSelectionPage() {
    final goals = [
      {'title': 'Prepare for GRE Test', 'subtitle': 'Comprehensive vocabulary for the exam', 'icon': Icons.school},
      {'title': 'Improve English Vocabulary', 'subtitle': 'Expand your word knowledge', 'icon': Icons.book},
      {'title': 'Academic Enhancement', 'subtitle': 'Better reading and writing skills', 'icon': Icons.account_balance},
      {'title': 'Personal Development', 'subtitle': 'Learn for self-improvement', 'icon': Icons.person},
    ];

    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Icon(
            Icons.flag,
            size: 80.sp,
            color: Themecolor.white,
          ),
          SizedBox(height: 32.h),
          Text(
            'What\'s your learning goal?',
            style: GoogleFonts.poppins(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            'This helps us personalize your learning experience',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),
          Expanded(
            child: ListView.builder(
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                final isSelected = selectedGoal == goal['title'];
                
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedGoal = goal['title'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Themecolor.white.withOpacity(0.2)
                            : Themecolor.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected 
                              ? Themecolor.white
                              : Themecolor.white.withOpacity(0.3),
                          width: isSelected ? 2.w : 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            goal['icon'] as IconData,
                            color: Themecolor.white,
                            size: 24.sp,
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  goal['title'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Themecolor.white,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  goal['subtitle'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    color: Themecolor.white.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: Themecolor.white,
                              size: 24.sp,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframePage() {
    final timeframes = [
      {'title': '1-2 months', 'subtitle': 'Intensive preparation'},
      {'title': '3-6 months', 'subtitle': 'Steady improvement'},
      {'title': '6+ months', 'subtitle': 'Long-term learning'},
      {'title': 'No specific deadline', 'subtitle': 'Learning at my own pace'},
    ];

    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Icon(
            Icons.schedule,
            size: 80.sp,
            color: Themecolor.white,
          ),
          SizedBox(height: 32.h),
          Text(
            'How much time do you have?',
            style: GoogleFonts.poppins(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            'We\'ll adjust your learning pace accordingly',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),
          Expanded(
            child: ListView.builder(
              itemCount: timeframes.length,
              itemBuilder: (context, index) {
                final timeframe = timeframes[index];
                final isSelected = selectedTimeframe == timeframe['title'];
                
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedTimeframe = timeframe['title'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Themecolor.white.withOpacity(0.2)
                            : Themecolor.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected 
                              ? Themecolor.white
                              : Themecolor.white.withOpacity(0.3),
                          width: isSelected ? 2.w : 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  timeframe['title'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Themecolor.white,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  timeframe['subtitle'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    color: Themecolor.white.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: Themecolor.white,
                              size: 24.sp,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyPage() {
    final difficulties = [
      {
        'title': 'Beginner',
        'subtitle': 'New to advanced vocabulary',
        'description': 'Start with fundamental words and basic concepts',
        'color': Themecolor.green,
      },
      {
        'title': 'Intermediate',
        'subtitle': 'Some vocabulary knowledge',
        'description': 'Mix of common and challenging words',
        'color': Themecolor.orange,
      },
      {
        'title': 'Advanced',
        'subtitle': 'Strong vocabulary base',
        'description': 'Focus on complex and nuanced words',
        'color': Themecolor.red,
      },
    ];

    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Icon(
            Icons.trending_up,
            size: 80.sp,
            color: Themecolor.white,
          ),
          SizedBox(height: 32.h),
          Text(
            'What\'s your current level?',
            style: GoogleFonts.poppins(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            'Don\'t worry, you can always adjust this later',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),
          Expanded(
            child: ListView.builder(
              itemCount: difficulties.length,
              itemBuilder: (context, index) {
                final difficulty = difficulties[index];
                final isSelected = selectedDifficulty == difficulty['title'];
                
                return Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedDifficulty = difficulty['title'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? Themecolor.white.withOpacity(0.2)
                            : Themecolor.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected 
                              ? Themecolor.white
                              : Themecolor.white.withOpacity(0.3),
                          width: isSelected ? 2.w : 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12.w,
                            height: 60.h,
                            decoration: BoxDecoration(
                              color: difficulty['color'] as Color,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  difficulty['title'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Themecolor.white,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  difficulty['subtitle'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    color: Themecolor.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  difficulty['description'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    color: Themecolor.white.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: Themecolor.white,
                              size: 24.sp,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionPage() {
    return Container(
      padding: EdgeInsets.all(32.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            height: 120.h,
            decoration: BoxDecoration(
              color: Themecolor.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              size: 80.sp,
              color: Themecolor.white,
            ),
          ),
          SizedBox(height: 40.h),
          Text(
            'You\'re all set!',
            style: GoogleFonts.poppins(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            'Your personalized learning experience is ready',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              color: Themecolor.white.withOpacity(0.9),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          
          // Summary card
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Themecolor.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                Text(
                  'Your Setup Summary',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Themecolor.white,
                  ),
                ),
                SizedBox(height: 20.h),
                _buildSummaryItem('Goal', selectedGoal),
                _buildSummaryItem('Timeframe', selectedTimeframe),
                _buildSummaryItem('Level', selectedDifficulty),
              ],
            ),
          ),
          
          SizedBox(height: 32.h),
          
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Themecolor.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Themecolor.white,
                  size: 20.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Ready to start your vocabulary journey!',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Themecolor.white.withOpacity(0.9),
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

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.white.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Themecolor.white,
            ),
          ),
        ],
      ),
    );
  }

  String _getNextButtonText() {
    if (currentPage < pages.length) {
      return 'Next';
    } else if (currentPage == totalPages - 1) {
      return 'Get Started!';
    } else {
      return 'Continue';
    }
  }

  void _skipToSetup() {
    pageController.animateToPage(
      pages.length,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleNext() {
    if (currentPage < totalPages - 1) {
      // Validation for setup pages
      if (currentPage == pages.length && selectedGoal.isEmpty) {
        _showValidationError('Please select your learning goal');
        return;
      }
      if (currentPage == pages.length + 1 && selectedTimeframe.isEmpty) {
        _showValidationError('Please select your timeframe');
        return;
      }
      if (currentPage == pages.length + 2 && selectedDifficulty.isEmpty) {
        _showValidationError('Please select your difficulty level');
        return;
      }

      pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Complete onboarding
      _completeOnboarding();
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Themecolor.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  void _completeOnboarding() async {
    // Save onboarding preferences
    await SharedPrefsHelper.saveBool('onboarding_completed', true);
    await SharedPrefsHelper.saveString('user_goal', selectedGoal);
    await SharedPrefsHelper.saveString('user_timeframe', selectedTimeframe);
    await SharedPrefsHelper.saveString('user_difficulty', selectedDifficulty);

    // Navigate to main app
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => MainHomePage(db: widget.db),
        ),
        (route) => false,
      );
    }
  }
}