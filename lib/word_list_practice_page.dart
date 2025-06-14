import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';
import 'package:lottie/lottie.dart';

class WordListPracticePage extends StatefulWidget {
  WordDatabase db;
  int currentIndex;
  final List<Map<String, String>> wordList;
  bool? correctAnswer;
  
  WordListPracticePage({
    super.key,
    required this.db,
    required this.currentIndex,
    required this.wordList,
  });

  @override
  State<WordListPracticePage> createState() => _WordListPracticePageState();
}

class _WordListPracticePageState extends State<WordListPracticePage> {
  final TTSService ttsService = TTSService();
  bool spellOutEnabled = false;
  Timer? inactivityTimer;
  int timeInterval = 10;

  @override
  void initState() {
    super.initState();
    _speakWordIfEnabled();
  }

  bool getSpellOutPreference(){
    return SharedPrefsHelper.getBool("spell_out");
  }

  void _speakWordIfEnabled() {
    if (spellOutEnabled) {
      final wordData = widget.wordList[widget.currentIndex];
      ttsService.speak("${wordData["word"]}");
    }
  }

  void _resetInactivityTimer() {
    inactivityTimer?.cancel();
  }

  @override
  void dispose() {
    inactivityTimer?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final wordData = widget.wordList[widget.currentIndex];
    final options = _generateRandomOptions(widget.wordList, wordData);
    
    return Scaffold(
      backgroundColor: Themecolor.white,
      appBar: AppBar(
        backgroundColor: Themecolor.primaryColorPurple,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Word Practice",
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.w),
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
                  // Progress Info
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
                          child: _buildProgressInfo(
                            "Word",
                            "${widget.currentIndex + 1} of ${widget.wordList.length}",
                          ),
                        ),
                        Container(
                          width: 1.w,
                          height: 40.h,
                          color: Themecolor.white.withOpacity(0.3),
                        ),
                        Expanded(
                          child: _buildProgressInfo(
                            "Type",
                            "Vocabulary",
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Settings Summary
                  Row(
                    children: [
                      Expanded(
                        child: _buildSettingInfo("Dictate", "1 Time(s)"),
                      ),
                      Expanded(
                        child: _buildSettingInfo("Interval", "5 Sec(s)"),
                      ),
                      Expanded(
                        child: _buildSettingInfo("Mode", "Practice"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Content Section
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    
                    // Word Display Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Color(0xffF8F9FA),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Themecolor.borderColor,
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Word",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      color: Themecolor.greyText,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "${wordData["word"]}",
                                    style: GoogleFonts.poppins(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              if (!spellOutEnabled)
                                ElevatedButton.icon(
                                  onPressed: () {
                                    ttsService.speak("${wordData["word"]}");
                                  },
                                  icon: Icon(
                                    Icons.volume_up,
                                    size: 18.sp,
                                  ),
                                  label: Text(
                                    "Pronounce",
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Themecolor.primaryColorPurple,
                                    foregroundColor: Themecolor.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 8.h,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Instructions
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Themecolor.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Themecolor.orange.withOpacity(0.3),
                          width: 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Themecolor.orange,
                            size: 20.sp,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "Select the correct meaning for the word above",
                              style: GoogleFonts.poppins(
                                fontSize: 14.sp,
                                color: Themecolor.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 20.h),
                    
                    // Options List
                    ...options.asMap().entries.map((entry) {
                      int index = entry.key;
                      Map<String, String> option = entry.value;
                      
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        child: OptionsWidget(
                          label: option["meanings"]!,
                          isCorrect: option["isCorrect"] == "true",
                          optionIndex: index,
                          onOptionSelected: () {
                            _handleOptionSelection(
                              context,
                              option["isCorrect"] == "true",
                              wordData["word"],
                              wordData["meanings"],
                            );
                          },
                        ),
                      );
                    }).toList(),
                    
                    SizedBox(height: 24.h),
                    
                    // Skip Button
                    TextButton.icon(
                      onPressed: () {
                        _handleSkip(context, widget.currentIndex);
                      },
                      icon: Icon(
                        Icons.skip_next,
                        size: 18.sp,
                        color: Themecolor.greyText,
                      ),
                      label: Text(
                        "Skip this word",
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Themecolor.greyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Section
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Themecolor.white,
                border: Border(
                  top: BorderSide(
                    color: Themecolor.borderColor,
                    width: 1.w,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showExitDialog(context);
                  },
                  icon: Icon(
                    Icons.exit_to_app,
                    size: 18.sp,
                    color: Themecolor.red,
                  ),
                  label: Text(
                    "Exit Practice",
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Themecolor.red,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: Themecolor.red,
                      width: 1.w,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.8),
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.7),
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Exit Practice?',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.red,
            ),
          ),
          content: Text(
            'Your progress will be saved. Are you sure you want to exit?',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.greyText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Continue',
                style: GoogleFonts.poppins(
                  color: Themecolor.greyText,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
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
                'Exit',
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

  void _handleSkip(BuildContext context, int currentIndex) {
    if (currentIndex + 1 < widget.wordList.length) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WordListPracticePage(
            db: widget.db,
            currentIndex: currentIndex + 1,
            wordList: widget.wordList,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  List<Map<String, String>> _generateRandomOptions(
      List<Map<String, String>> wordList, Map<String, String> currentWord) {
    final random = Random();
    final options = <Map<String, String>>[];

    options.add({
      "meanings": currentWord["meanings"]!,
      "isCorrect": "true",
    });

    final incorrectOptions = wordList
        .where((word) => word["word"] != currentWord["word"])
        .toList()
      ..shuffle(random);

    for (int i = 0; i < min(3, incorrectOptions.length); i++) {
      options.add({
        "meanings": incorrectOptions[i]["meanings"]!,
        "isCorrect": "false",
      });
    }

    options.shuffle(random);
    return options;
  }

  void _handleOptionSelection(BuildContext context, bool isCorrect, String? word, String? meanings) async {
    if (!isCorrect) {
      ttsService.speak("$word means $meanings");
      await Future.delayed(Duration(seconds: 2, milliseconds: 500));
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return _AnimatedCircleDialog(isCorrect: isCorrect);
      },
    ).then((_) {
      _navigateToNextWord();
    });
  }

  void _navigateToNextWord() {
    if (widget.currentIndex + 1 < widget.wordList.length) {
      setState(() {
        widget.currentIndex++;
        _speakWordIfEnabled();
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  void didUpdateWidget(covariant WordListPracticePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _speakWordIfEnabled();
  }
}

class OptionsWidget extends StatefulWidget {
  final String label;
  final VoidCallback onOptionSelected;
  final bool isCorrect;
  final int optionIndex;

  OptionsWidget({
    super.key,
    required this.label,
    required this.onOptionSelected,
    required this.isCorrect,
    required this.optionIndex,
  });

  @override
  State<OptionsWidget> createState() => _OptionsWidgetState();
}

class _OptionsWidgetState extends State<OptionsWidget> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startInactivityTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startInactivityTimer() async {
    int timeInterval = SharedPrefsHelper.getInt("time_interval");
    _timer = Timer(Duration(seconds: timeInterval), () {
      if (mounted) {
        widget.onOptionSelected();
      }
    });
  }

  void _handleUserInteraction() {
    _timer?.cancel();
    widget.onOptionSelected();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _handleUserInteraction,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: double.infinity,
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
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              decoration: BoxDecoration(
                color: Themecolor.primaryColorPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + widget.optionIndex), // A, B, C, D
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Themecolor.primaryColorPurple,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                widget.label,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedCircleDialog extends StatefulWidget {
  final bool isCorrect;

  const _AnimatedCircleDialog({required this.isCorrect});

  @override
  State<_AnimatedCircleDialog> createState() => _AnimatedCircleDialogState();
}

class _AnimatedCircleDialogState extends State<_AnimatedCircleDialog>
    with SingleTickerProviderStateMixin {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      setState(() {
        _opacity = 1.0;
      });
    });

    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _opacity = 0.0;
      });
    });

    Future.delayed(Duration(seconds: 1), () {
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: Duration(milliseconds: 100),
        child: Lottie.asset(
          widget.isCorrect ? 'assets/success_animation.json' : "assets/failure_animation.json",
          height: 200.h,
        ),
      ),
    );
  }
}