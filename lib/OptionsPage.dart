import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For number input restriction
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';

class OptionsPage extends StatefulWidget {
  @override
  _OptionsPageState createState() => _OptionsPageState();
}

class _OptionsPageState extends State<OptionsPage> {
  bool isAutoMoveOn = false;
  bool isSpellOut = false;
  int timeInterval = 5; // Default value for the time interval

  final TextEditingController _timeIntervalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Load preferences for the switches and time interval
  void _loadPreferences() {
    setState(() {
      isAutoMoveOn = SharedPrefsHelper.getBool('auto_move_on', defaultValue: false);
      isSpellOut = SharedPrefsHelper.getBool('spell_out', defaultValue: false);
      timeInterval = SharedPrefsHelper.getInt('time_interval', defaultValue: 5);
      _timeIntervalController.text = timeInterval.toString();
    });
  }

  // Save the preference when toggled
  void _toggleAutoMoveOn(bool value) {
    setState(() {
      isAutoMoveOn = value;
      SharedPrefsHelper.saveBool('auto_move_on', value);
    });
  }

  void _toggleSpellOut(bool value) {
    setState(() {
      isSpellOut = value;
      SharedPrefsHelper.saveBool('spell_out', value);
    });
  }

  // Save the time interval value
  void _saveTimeInterval(String value) {
    int? interval = int.tryParse(value);
    if (interval != null && interval > 0) {
      setState(() {
        timeInterval = interval;
        SharedPrefsHelper.saveInt('time_interval', interval);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Themecolor.white,
            size: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 20.sp,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              
              Text(
                'Practice Settings',
                style: GoogleFonts.poppins(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              SizedBox(height: 8.h),
              
              Text(
                'Customize your learning experience',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  color: Themecolor.greyText,
                ),
              ),
              
              SizedBox(height: 32.h),
              
              // Auto Move On Setting
              _buildSettingCard(
                icon: Icons.auto_mode,
                title: 'Automatically Move On',
                subtitle: 'Proceed to next word automatically after timer',
                child: Switch(
                  value: isAutoMoveOn,
                  onChanged: _toggleAutoMoveOn,
                  activeColor: Themecolor.primaryColorPurple,
                  activeTrackColor: Themecolor.primaryColorPurple.withOpacity(0.3),
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Spell Out Setting
              _buildSettingCard(
                icon: Icons.record_voice_over,
                title: 'Spell Out Words',
                subtitle: 'Enable audio pronunciation for each word',
                child: Switch(
                  value: isSpellOut,
                  onChanged: _toggleSpellOut,
                  activeColor: Themecolor.primaryColorPurple,
                  activeTrackColor: Themecolor.primaryColorPurple.withOpacity(0.3),
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Time Interval Setting
              _buildSettingCard(
                icon: Icons.timer,
                title: 'Time Interval',
                subtitle: 'Duration before auto-advancing (seconds)',
                child: Container(
                  width: 80.w,
                  height: 40.h,
                  child: TextFormField(
                    controller: _timeIntervalController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Themecolor.primaryColorPurple,
                    ),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(color: Themecolor.borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(color: Themecolor.borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color: Themecolor.primaryColorPurple,
                          width: 2.w,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 8.h,
                      ),
                      filled: true,
                      fillColor: Themecolor.white,
                    ),
                    onChanged: _saveTimeInterval,
                  ),
                ),
              ),
              
              SizedBox(height: 32.h),
              
              // Additional Settings Section
              Text(
                'Additional Settings',
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              SizedBox(height: 16.h),
              
              _buildActionCard(
                icon: Icons.refresh,
                title: 'Reset Progress',
                subtitle: 'Clear all learning progress and start fresh',
                actionText: 'Reset',
                onTap: () {
                  _showResetDialog();
                },
                isDestructive: true,
              ),
              
              SizedBox(height: 16.h),
              
              _buildActionCard(
                icon: Icons.backup,
                title: 'Export Data',
                subtitle: 'Save your progress and preferences',
                actionText: 'Export',
                onTap: () {
                  // Handle export
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Export feature coming soon!'),
                      backgroundColor: Themecolor.primaryColorPurple,
                    ),
                  );
                },
              ),
              
              SizedBox(height: 16.h),
              
              _buildActionCard(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'App version and developer information',
                actionText: 'View',
                onTap: () {
                  _showAboutDialog();
                },
              ),
              
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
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
          child,
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Themecolor.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isDestructive 
                ? Themecolor.red.withOpacity(0.3) 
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
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: (isDestructive 
                    ? Themecolor.red 
                    : Themecolor.primaryColorPurple).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                icon,
                color: isDestructive 
                    ? Themecolor.red 
                    : Themecolor.primaryColorPurple,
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
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: isDestructive 
                    ? Themecolor.red.withOpacity(0.1)
                    : Themecolor.primaryColorPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                actionText,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: isDestructive 
                      ? Themecolor.red 
                      : Themecolor.primaryColorPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

void _showResetDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Reset Progress',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Themecolor.red,
          ),
        ),
        content: Text(
          'This will permanently delete all your learning progress, bookmarks, and statistics. This action cannot be undone.',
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
              // Show loading
              Navigator.pop(context);
              
              // Show loading dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  content: Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 20.w),
                      Text(
                        'Resetting progress...',
                        style: GoogleFonts.poppins(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
              );
              
              // Actually reset the progress
              final success = await ProgressService.resetUserProgress();
              
              // Close loading dialog
              Navigator.pop(context);
              
              // Show result
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success 
                        ? 'Progress reset successfully!' 
                        : 'Failed to reset progress. Please try again.',
                  ),
                  backgroundColor: success ? Themecolor.green : Themecolor.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Themecolor.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Reset',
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



  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'About GRE Word Master',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.primaryColorPurple,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version 1.0.0',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'A comprehensive GRE vocabulary learning app designed to help students master essential words through interactive practice and spaced repetition.',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Themecolor.greyText,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Developed with ❤️ for GRE aspirants',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: Themecolor.greyText,
                  fontStyle: FontStyle.italic,
                ),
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

// Add this method for export functionality:
void _handleExportData() async {
  try {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20.w),
            Text(
              'Exporting data...',
              style: GoogleFonts.poppins(fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
    
    // Export data
    final exportData = await ProgressService.exportUserData();
    
    // Close loading
    Navigator.pop(context);
    
    if (exportData.isNotEmpty) {
      // In a real app, you'd save this to a file or share it
      // For now, we'll just show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data exported successfully!'),
          backgroundColor: Themecolor.green,
          action: SnackBarAction(
            label: 'View',
            textColor: Themecolor.white,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Export Data'),
                  content: SingleChildScrollView(
                    child: Text(
                      'Export contains:\n'
                      '• ${exportData['statistics']?['total_words_seen'] ?? 0} words practiced\n'
                      '• ${exportData['statistics']?['words_mastered'] ?? 0} words mastered\n'
                      '• ${(exportData['bookmarks'] as List?)?.length ?? 0} bookmarked words\n'
                      '• Complete progress history',
                      style: GoogleFonts.poppins(fontSize: 12.sp),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No data to export'),
          backgroundColor: Themecolor.orange,
        ),
      );
    }
  } catch (e) {
    Navigator.pop(context); // Close loading if still open
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Export failed. Please try again.'),
        backgroundColor: Themecolor.red,
      ),
    );
  }
}

  @override
  void dispose() {
    _timeIntervalController.dispose();
    super.dispose();
  }
}