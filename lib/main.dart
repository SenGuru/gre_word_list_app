import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/OptionsPage.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/account_selection_first.dart';
import 'package:gre_word_list_app/account_selection_second.dart';
import 'package:gre_word_list_app/bookmarks_page.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/notes_management_page.dart';
import 'package:gre_word_list_app/onboarding_flow.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/select_set_page.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/landing_page.dart';
import 'package:gre_word_list_app/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = WordDatabase.instance;

  // Initialize shared preferences
  await SharedPrefsHelper.init();
  
  // Test database initialization
  try {
    await db.database;
    print("Database initialized successfully!");
  } catch (e) {
    print("Error initializing database: $e");
  }

  runApp(MyApp(db: db));
}

class MyApp extends StatelessWidget {
  final WordDatabase db;
  MyApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932), // iPhone 15 Pro Max design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final textTheme = Theme.of(context).textTheme;
        return MaterialApp(
          color: Themecolor.white,
          theme: ThemeData(
            textTheme: GoogleFonts.poppinsTextTheme(textTheme).copyWith(
              bodyMedium: GoogleFonts.poppins(textStyle: textTheme.bodyMedium),
            ),
          ),
          title: 'GRE Word Master',
          home: FutureBuilder<Map<String, dynamic>>(
            future: _checkAppState(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingScreen();
              }
              
              final appState = snapshot.data ?? {};
              final isLoggedIn = appState['isLoggedIn'] ?? false;
              final needsOnboarding = appState['needsOnboarding'] ?? false;
              
              if (!isLoggedIn) {
                // Not logged in -> Landing Page
                return LandingPage();
              } else if (needsOnboarding) {
                // Logged in but new user -> Onboarding
                return OnboardingFlow(db: db);
              } else {
                // Logged in existing user -> Main App
                return MainHomePage(db: db);
              }
            },
          ),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  Future<Map<String, dynamic>> _checkAppState() async {
    final isLoggedIn = AuthService.isLoggedIn();
    bool needsOnboarding = false;
    
    if (isLoggedIn) {
      // Only check onboarding for logged in users
      // Check if onboarding was completed
      final onboardingCompleted = SharedPrefsHelper.getBool('onboarding_completed', defaultValue: false);
      
      if (!onboardingCompleted) {
        // Check if this is a newly registered user (created within last 10 minutes)
        final user = await AuthService.getCurrentUser();
        if (user != null) {
          final userCreatedAt = user['createdAt'] as String?;
          if (userCreatedAt != null) {
            try {
              final createdDate = DateTime.parse(userCreatedAt);
              final now = DateTime.now();
              final isNewUser = now.difference(createdDate).inMinutes < 10;
              
              needsOnboarding = isNewUser;
            } catch (e) {
              // If date parsing fails, assume they need onboarding if it wasn't completed
              needsOnboarding = true;
            }
          } else {
            // No creation date, check onboarding completion
            needsOnboarding = true;
          }
        }
      }
    }
    
    return {
      'isLoggedIn': isLoggedIn,
      'needsOnboarding': needsOnboarding,
    };
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Themecolor.primaryColorPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                color: Themecolor.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.school,
                size: 60.sp,
                color: Themecolor.primaryColorPurple,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'GRE Word Master',
              style: GoogleFonts.poppins(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: Themecolor.white,
              ),
            ),
            SizedBox(height: 16.h),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Themecolor.white),
            ),
          ],
        ),
      ),
    );
  }
}

class MainHomePage extends StatefulWidget {
  final WordDatabase db;
  MainHomePage({super.key, required this.db});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  Map<String, dynamic>? currentUser;
  Map<String, dynamic> userStats = {};
  bool isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadUserStats();
  }

  void _loadCurrentUser() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) {
      setState(() {
        currentUser = user;
      });
    }
  }

  void _loadUserStats() async {
    final stats = await ProgressService.getUserStatistics();
    if (mounted) {
      setState(() {
        userStats = stats;
        isLoadingStats = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.primaryColorPurple,
      body: Column(
        children: [
          // Fixed Header Section - Fill top area
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: MediaQuery.of(context).padding.top + 20.h,
              bottom: 24.h,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Themecolor.primaryColorPurple,
                  Themecolor.primaryColorPurpleSwatch,
                ],
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 35.r,
                      backgroundColor: Themecolor.white,
                      child: Icon(
                        Icons.person,
                        size: 35.sp,
                        color: Themecolor.primaryColorPurple,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello, ${currentUser?['name']?.split(' ').first ?? 'User'}",
                            style: GoogleFonts.poppins(
                              color: Themecolor.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "Ready to master new words?",
                            style: GoogleFonts.poppins(
                              color: Themecolor.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                              fontSize: 14.sp,
                            ),
                          )
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _showProfileMenu,
                      child: CircleAvatar(
                        radius: 22.r,
                        backgroundColor: Themecolor.white,
                        child: Icon(
                          Icons.person,
                          size: 24.sp,
                          color: Themecolor.primaryColorPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                
                // Stats Summary
                if (!isLoadingStats)
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Themecolor.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Themecolor.white.withOpacity(0.2),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            "Words Seen",
                            "${userStats['total_words_seen'] ?? 0}",
                          ),
                        ),
                        Container(
                          width: 1.w,
                          height: 30.h,
                          color: Themecolor.white.withOpacity(0.3),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            "Mastered",
                            "${userStats['words_mastered'] ?? 0}",
                          ),
                        ),
                        Container(
                          width: 1.w,
                          height: 30.h,
                          color: Themecolor.white.withOpacity(0.3),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            "Accuracy",
                            "${_calculateAccuracy()}%",
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Scrollable Content with rounded top
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Themecolor.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    
                    // Quick Actions Section
                    Text(
                      "Quick Actions",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            title: "Start Practice",
                            subtitle: "Begin your session",
                            icon: Icons.play_circle_filled,
                            color: Themecolor.primaryColorPurple,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => AccountSelectionFirstStage(db: widget.db),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            title: "Review Words",
                            subtitle: "Browse word sets",
                            icon: Icons.library_books,
                            color: Themecolor.orange,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => SelectSetPage(db: widget.db),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Study Sets Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Study Sets",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 20.sp,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => SelectSetPage(db: widget.db),
                              ),
                            );
                          },
                          child: Text(
                            "View All",
                            style: GoogleFonts.poppins(
                              color: Themecolor.primaryColorPurple,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    
                    SizedBox(
                      height: 160.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 5,
                        itemBuilder: (context, index) {
                          return Container(
                            width: 160.w,
                            margin: EdgeInsets.only(right: 12.w),
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Themecolor.white,
                              borderRadius: BorderRadius.circular(12.r),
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
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(6.w),
                                      decoration: BoxDecoration(
                                        color: Themecolor.primaryColorPurple.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Icon(
                                        Icons.book,
                                        color: Themecolor.primaryColorPurple,
                                        size: 16.sp,
                                      ),
                                    ),
                                    Spacer(),
                                    Text(
                                      "${index + 1}",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.sp,
                                        color: Themecolor.greyText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  "Set ${index + 1}",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                FutureBuilder<int>(
                                  future: widget.db.getWordCountInSet(index + 1),
                                  builder: (context, snapshot) {
                                    return Text(
                                      "${snapshot.data ?? 0} words",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.sp,
                                        color: Themecolor.greyText,
                                      ),
                                    );
                                  },
                                ),
                                Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  height: 28.h,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => AccountSelectionSecondStage(
                                            db: widget.db,
                                            setNumber: index,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Themecolor.primaryColorPurple,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      elevation: 0,
                                      padding: EdgeInsets.symmetric(vertical: 4.h),
                                    ),
                                    child: Text(
                                      "Study",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Themecolor.white,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Tools Section
                    Text(
                      "Tools & Library",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    
                    _buildToolItem(
                      context,
                      icon: Icons.bookmark,
                      title: "Bookmarked Words",
                      subtitle: "Review your saved vocabulary",
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BookmarksPage(),
                          ),
                        );
                      },
                    ),
                    
                    _buildToolItem(
                      context,
                      icon: Icons.note_alt,
                      title: "My Notes",
                      subtitle: "View and manage your personal notes",
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => NotesManagementPage(),
                          ),
                        );
                      },
                    ),
                    
                    _buildToolItem(
                      context,
                      icon: Icons.analytics_outlined,
                      title: "Progress Analytics",
                      subtitle: "View detailed learning statistics",
                      onTap: () {
                        _showProgressDialog();
                      },
                    ),
                    
                    _buildToolItem(
                      context,
                      icon: Icons.settings,
                      title: "App Settings",
                      subtitle: "Customize your learning experience",
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OptionsPage(),
                          ),
                        );
                      },
                    ),
                    
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.8),
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _calculateAccuracy() {
    final totalAttempts = userStats['total_attempts'] ?? 0;
    final correctAttempts = userStats['correct_attempts'] ?? 0;
    
    if (totalAttempts == 0) return "0";
    return ((correctAttempts / totalAttempts) * 100).toStringAsFixed(0);
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1.w,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 32.sp,
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Themecolor.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Themecolor.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Themecolor.borderColor,
              width: 1.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Themecolor.primaryColorPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  icon,
                  color: Themecolor.primaryColorPurple,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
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
      ),
    );
  }

  void _showProgressDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Your Progress',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.primaryColorPurple,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildProgressItem(
                'Words Practiced',
                '${userStats['total_words_seen'] ?? 0}',
                Themecolor.primaryColorPurple,
              ),
              SizedBox(height: 12.h),
              _buildProgressItem(
                'Words Mastered',
                '${userStats['words_mastered'] ?? 0}',
                Themecolor.green,
              ),
              SizedBox(height: 12.h),
              _buildProgressItem(
                'Total Attempts',
                '${userStats['total_attempts'] ?? 0}',
                Themecolor.orange,
              ),
              SizedBox(height: 12.h),
              _buildProgressItem(
                'Accuracy Rate',
                '${_calculateAccuracy()}%',
                _calculateAccuracy() == "0" ? Themecolor.greyText : 
                int.parse(_calculateAccuracy()) >= 80 ? Themecolor.green :
                int.parse(_calculateAccuracy()) >= 60 ? Themecolor.orange : Themecolor.red,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Themecolor.primaryColorPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'OK',
                style: GoogleFonts.poppins(
                  color: Themecolor.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProgressItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            color: Themecolor.greyText,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Themecolor.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(top: 12.h),
                decoration: BoxDecoration(
                  color: Themecolor.greyText.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    // User Info
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30.r,
                          backgroundColor: Themecolor.primaryColorPurple.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            size: 30.sp,
                            color: Themecolor.primaryColorPurple,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentUser?['name'] ?? 'User',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                currentUser?['email'] ?? 'user@example.com',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Themecolor.greyText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Menu Items
                    _buildProfileMenuItem(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      onTap: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Profile editing coming soon!'),
                            backgroundColor: Themecolor.primaryColorPurple,
                          ),
                        );
                      },
                    ),
                    
                    _buildProfileMenuItem(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => OptionsPage(),
                          ),
                        );
                      },
                    ),
                    
                    _buildProfileMenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      onTap: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Help center coming soon!'),
                            backgroundColor: Themecolor.primaryColorPurple,
                          ),
                        );
                      },
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    Divider(color: Themecolor.borderColor),
                    
                    SizedBox(height: 12.h),
                    
                    _buildProfileMenuItem(
                      icon: Icons.logout,
                      title: 'Logout',
                      isDestructive: true,
                      onTap: () {
                        Navigator.pop(context);
                        _showLogoutDialog();
                      },
                    ),
                    
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Themecolor.red : Themecolor.primaryColorPurple,
        size: 24.sp,
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: isDestructive ? Themecolor.red : Colors.black87,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16.sp,
        color: Themecolor.greyText,
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Logout',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.red,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.greyText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Themecolor.greyText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await AuthService.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => MyApp(db: widget.db),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Themecolor.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  color: Themecolor.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}