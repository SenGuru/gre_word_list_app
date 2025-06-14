import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/progress_service.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';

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
  bool isAutoMoveOn = false;
  bool isSpellOut = false;
  Timer? autoMoveTimer;
  int timeInterval = 5;
  bool isAnswered = false;
  bool? selectedAnswer;
  
  // Store the options to prevent regeneration
  List<Map<String, String>> currentOptions = [];
  int remainingTime = 0; // Add timer countdown
  Timer? countdownTimer; // Add countdown timer

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _generateOptions(); // Generate options once
    _speakWordIfEnabled();
    _startAutoMoveTimer();
  }

  void _loadPreferences() {
    setState(() {
      isAutoMoveOn = SharedPrefsHelper.getBool('auto_move_on', defaultValue: false);
      isSpellOut = SharedPrefsHelper.getBool('spell_out', defaultValue: false);
      timeInterval = SharedPrefsHelper.getInt('time_interval', defaultValue: 5);
    });
  }

  void _generateOptions() {
    final wordData = widget.wordList[widget.currentIndex];
    currentOptions = _generateRandomOptions(widget.wordList, wordData);
  }

  void _speakWordIfEnabled() {
    if (isSpellOut) {
      final wordData = widget.wordList[widget.currentIndex];
      ttsService.speak("${wordData["word"]}");
    }
  }

  void _startAutoMoveTimer() {
    autoMoveTimer?.cancel();
    countdownTimer?.cancel();
    
    if (isAutoMoveOn && !isAnswered) {
      remainingTime = timeInterval;
      
      // Start countdown timer
      countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (mounted && !isAnswered) {
          setState(() {
            remainingTime--;
          });
          
          if (remainingTime <= 0) {
            timer.cancel();
            _handleSkip(context, widget.currentIndex);
          }
        } else {
          timer.cancel();
        }
      });
      
      // Main auto move timer (backup)
      autoMoveTimer = Timer(Duration(seconds: timeInterval), () {
        if (mounted && !isAnswered) {
          _handleSkip(context, widget.currentIndex);
        }
      });
    } else {
      remainingTime = 0;
    }
  }

  void _resetAutoMoveTimer() {
    autoMoveTimer?.cancel();
    countdownTimer?.cancel();
    _startAutoMoveTimer();
  }

  @override
  void dispose() {
    autoMoveTimer?.cancel();
    countdownTimer?.cancel();
    ttsService.stop();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final wordData = widget.wordList[widget.currentIndex];
    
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _buildSettingInfo("Audio", isSpellOut ? "ON" : "OFF"),
                      ),
                      Expanded(
                        child: _buildSettingInfo("Auto Move", isAutoMoveOn ? "ON" : "OFF"),
                      ),
                      Expanded(
                        child: _buildSettingInfo("Timer", _getTimerDisplay()),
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
                              Expanded(
                                child: Column(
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
                              ),
                              SizedBox(width: 12.w),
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
                    
                    // Options List - Use stored options instead of regenerating
                    ...currentOptions.asMap().entries.map((entry) {
                      int index = entry.key;
                      Map<String, String> option = entry.value;
                      
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        child: OptionsWidget(
                          label: option["meanings"]!,
                          isCorrect: option["isCorrect"] == "true",
                          optionIndex: index,
                          isAnswered: isAnswered,
                          onOptionSelected: () {
                            if (!isAnswered) {
                              _handleOptionSelection(
                                context,
                                option["isCorrect"] == "true",
                                wordData["word"],
                                wordData["meanings"],
                              );
                            }
                          },
                        ),
                      );
                    }).toList(),
                    
                    SizedBox(height: 24.h),
                    
                    // Skip Button
                    if (!isAnswered)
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
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Themecolor.white.withOpacity(0.7),
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Themecolor.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _getTimerDisplay() {
    if (!isAutoMoveOn) {
      return "OFF";
    } else if (isAnswered) {
      return "${timeInterval}s";
    } else if (remainingTime > 0) {
      return "${remainingTime}s";
    } else {
      return "${timeInterval}s";
    }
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

  List<Map<String, String>> _generateRandomOptions(
      List<Map<String, String>> wordList, Map<String, String> currentWord) {
    final random = Random();
    final options = <Map<String, String>>[];

    // Add the correct answer
    options.add({
      "meanings": currentWord["meanings"]!,
      "isCorrect": "true",
    });

    // Get incorrect options
    final incorrectOptions = wordList
        .where((word) => word["word"] != currentWord["word"])
        .toList();
    
    // Shuffle the incorrect options
    incorrectOptions.shuffle(random);

    // Add up to 3 incorrect options
    for (int i = 0; i < min(3, incorrectOptions.length); i++) {
      options.add({
        "meanings": incorrectOptions[i]["meanings"]!,
        "isCorrect": "false",
      });
    }

    // Shuffle all options so correct answer isn't always first
    options.shuffle(random);
    return options;
  }

  void _navigateToNextWord() {
    if (widget.currentIndex + 1 < widget.wordList.length) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WordListPracticePage(
            db: widget.db,
            currentIndex: widget.currentIndex + 1,
            wordList: widget.wordList,
          ),
        ),
      );
    } else {
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Practice Complete!',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Themecolor.green,
            ),
          ),
          content: Text(
            'Congratulations! You have completed all ${widget.wordList.length} words.',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Themecolor.greyText,
            ),
          ),
          actions: [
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
                backgroundColor: Themecolor.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Done',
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

  void _handleOptionSelection(BuildContext context, bool isCorrect, String? word, String? meanings) async {
    // Cancel auto move timer and countdown
    autoMoveTimer?.cancel();
    countdownTimer?.cancel();
    
    setState(() {
      isAnswered = true;
      selectedAnswer = isCorrect;
    });

    // Record the attempt in progress tracking
    await ProgressService.recordWordAttempt(
      word: word!,
      isCorrect: isCorrect,
      customStatus: isCorrect ? 'correct' : 'incorrect',
    );

    // If correct, mark as mastered
    if (isCorrect) {
      await ProgressService.markWordAsMastered(word);
    }

    // Play TTS for incorrect answers
    if (!isCorrect) {
      try {
        await ttsService.speak("$word means $meanings");
        await Future.delayed(Duration(seconds: 3));
      } catch (e) {
        print("TTS Error: $e");
        await Future.delayed(Duration(seconds: 2));
      }
    }
    
    // Show success/failure animation
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder: (BuildContext context) {
          return _SimpleAnimationDialog(isCorrect: isCorrect);
        },
      ).then((_) {
        if (mounted) {
          _navigateToNextWord();
        }
      });
    }
  }

  void _handleSkip(BuildContext context, int currentIndex) async {
    autoMoveTimer?.cancel();
    countdownTimer?.cancel();
    setState(() {
      isAnswered = true;
    });
    
    // Record the skip as an attempt
    final wordData = widget.wordList[currentIndex];
    await ProgressService.recordWordAttempt(
      word: wordData["word"]!,
      isCorrect: false,
      customStatus: 'skipped',
    );
    
    Future.delayed(Duration(milliseconds: 500), () {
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
        _showCompletionDialog();
      }
    });
  }
}

class OptionsWidget extends StatelessWidget {
  final String label;
  final VoidCallback onOptionSelected;
  final bool isCorrect;
  final int optionIndex;
  final bool isAnswered;

  OptionsWidget({
    super.key,
    required this.label,
    required this.onOptionSelected,
    required this.isCorrect,
    required this.optionIndex,
    required this.isAnswered,
  });

  @override
  Widget build(BuildContext context) {
    Color? backgroundColor;
    Color? borderColor;
    
    if (isAnswered) {
      if (isCorrect) {
        backgroundColor = Themecolor.green.withOpacity(0.1);
        borderColor = Themecolor.green;
      } else {
        backgroundColor = Themecolor.red.withOpacity(0.1);
        borderColor = Themecolor.red;
      }
    }

    return InkWell(
      onTap: isAnswered ? null : onOptionSelected,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: backgroundColor ?? Themecolor.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: borderColor ?? Themecolor.borderColor,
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
                color: (borderColor ?? Themecolor.primaryColorPurple).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + optionIndex), // A, B, C, D
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: borderColor ?? Themecolor.primaryColorPurple,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ),
            if (isAnswered && isCorrect)
              Icon(
                Icons.check_circle,
                color: Themecolor.green,
                size: 24.sp,
              )
            else if (isAnswered && !isCorrect)
              Icon(
                Icons.cancel,
                color: Themecolor.red,
                size: 24.sp,
              ),
          ],
        ),
      ),
    );
  }
}

class _SimpleAnimationDialog extends StatefulWidget {
  final bool isCorrect;

  const _SimpleAnimationDialog({required this.isCorrect});

  @override
  State<_SimpleAnimationDialog> createState() => _SimpleAnimationDialogState();
}

class _SimpleAnimationDialogState extends State<_SimpleAnimationDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(0.0, 0.5),
    ));

    _controller.forward();

    // Auto dismiss after animation
    Timer(Duration(milliseconds: 2000), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                width: 120.w,
                height: 120.h,
                decoration: BoxDecoration(
                  color: widget.isCorrect ? Themecolor.green : Themecolor.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isCorrect ? Icons.check : Icons.close,
                  color: Colors.white,
                  size: 60.sp,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}