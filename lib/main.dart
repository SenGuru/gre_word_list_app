Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => AccountSelectionFirstStage(db: widget.db),
                              ),
                            );import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/OptionsPage.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/account_selection_first.dart';
import 'package:gre_word_list_app/account_selection_second.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/select_set_page.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/landing_page.dart';
import 'package:gre_word_list_app/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensures everything is loaded
  final db = WordDatabase.instance;

  // Initialize shared preferences
  await SharedPrefsHelper.init();
  // Optional: Test database initialization
  try {
    await db.database;
    print("Database initialized successfully!");
  } catch (e) {
    print("Error initializing database: $e");
  }
  final a = await db.database;
  print(await a);

  // Save a value to shared preferences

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
          home: LandingPage(), // Start with landing page
          debugShowCheckedModeBanner: false,
        );
      },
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

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  void _loadCurrentUser() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) {
      setState(() {
        currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      body: SafeArea(
        child: Column(
          children: [
            // Fixed Header Section
            Container(
              padding: EdgeInsets.all(24.w),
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
                  SizedBox(height: 20.h),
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
                              "Hello, Guru",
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
                      CircleAvatar(
                        radius: 22.r,
                        backgroundColor: Themecolor.white,
                        child: Icon(
                          Icons.notifications_outlined,
                          size: 24.sp,
                          color: Themecolor.primaryColorPurple,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
            
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Header Section
              Container(
                padding: EdgeInsets.all(24.w),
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
                    SizedBox(height: 20.h),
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
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Quick Actions Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                                  builder: (context) => AccountSelectionFirstStage(db: db),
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
                                  builder: (context) => SelectSetPage(db: db),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Study Sets Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                                builder: (context) => SelectSetPage(db: db),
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
                      height: 140.h,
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
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8.w),
                                      decoration: BoxDecoration(
                                        color: Themecolor.primaryColorPurple.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: Icon(
                                        Icons.book,
                                        color: Themecolor.primaryColorPurple,
                                        size: 20.sp,
                                      ),
                                    ),
                                    Spacer(),
                                    Text(
                                      "${index + 1}",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        color: Themecolor.greyText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  "Set ${index + 1}",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                FutureBuilder<int>(
                                  future: db.getWordCountInSet(index + 1),
                                  builder: (context, snapshot) {
                                    return Text(
                                      "${snapshot.data ?? 0} words",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        color: Themecolor.greyText,
                                      ),
                                    );
                                  },
                                ),
                                Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  height: 32.h,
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
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      "Study",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Themecolor.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
              
              // Tools Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tools & Settings",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    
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
                    
                    _buildToolItem(
                      context,
                      icon: Icons.analytics_outlined,
                      title: "Progress Analytics",
                      subtitle: "View detailed learning statistics",
                      onTap: () {
                        // Handle analytics navigation
                      },
                    ),
                    
                    _buildToolItem(
                      context,
                      icon: Icons.bookmark_border,
                      title: "Bookmarked Words",
                      subtitle: "Review your saved vocabulary",
                      onTap: () {
                        // Handle bookmarks navigation
                      },
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Themecolor.white,
          size: 24.sp,
        ),
        SizedBox(height: 8.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.8),
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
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
}