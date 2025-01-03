import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';
import 'package:gre_word_list_app/word_list_review_page.dart';
import 'package:lottie/lottie.dart';


class WordListPracticePage extends StatefulWidget {
  int currentIndex;
  final List<Map<String, String>> wordList;
  bool? correctAnswer;
  WordListPracticePage({
    super.key,
    required this.currentIndex,
    required this.wordList,
  });

  @override
  State<WordListPracticePage> createState() => _WordListPracticePageState();
}

class _WordListPracticePageState extends State<WordListPracticePage> {
   final TTSService ttsService = TTSService();

  @override
  Widget build(BuildContext context) {
    final wordData = widget.wordList[widget.currentIndex];
    final options = _generateRandomOptions(widget.wordList, wordData);
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Themecolor.white
        ),
        toolbarHeight: 40,
        backgroundColor: Themecolor.primaryColorPurple,
        automaticallyImplyLeading: false,
        title: Text("Word List Review", style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold), 
        )
      ),
        body: Container(
          color: Themecolor.white,
          child: Column(
            children: [
              Container(
                height: 200,
                width: 440,
                color: Themecolor.primaryColorPurple,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 20,
                    ),
                    InkWell(
                      onTap: (){
                        print("hello");
                      },
                      child: Container(
                                  alignment: Alignment.center,
                                  height: 100,
                                  width: 350,
                                  decoration: BoxDecoration(
                                    color: Themecolor.primaryColorPurpleSwatch,
                                    border: Border.all(color: Themecolor.primaryColorPurpleSwatch),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Word No", style: TextStyle(color: Themecolor.white),textScaler: TextScaler.linear(1.1),),
                          SizedBox(
                            height: 5,
                          ),
                          Text("${widget.currentIndex+1} of 100", textScaler: TextScaler.linear(1.4),style: TextStyle(fontWeight: FontWeight.bold, color: Themecolor.white),)
                        ],
                      ),
                      SizedBox(
                        width: 50,
                      ),
                      SizedBox(
                        height: 75,
                        child: VerticalDivider()
                        ),
                        SizedBox(
                        width: 50,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Word Type", style: TextStyle(color: Themecolor.white),textScaler: TextScaler.linear(1.1),),
                          SizedBox(
                            height: 5,
                          ),
                          Text("Noun", textScaler: TextScaler.linear(1.4),style: TextStyle(fontWeight: FontWeight.bold, color: Themecolor.white),)
                        ],
                      ),
                                        ],
                                      ),
                                ),
                    ),
          SizedBox(
            height: 10,
          ),
          Row(
            children: [
              SizedBox(
                width: 20,
              ),
              SizedBox(
                width: 120,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("No of times to Dictate", textScaler: TextScaler.linear(0.7),style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold),),
                    SizedBox(
                      height: 10,
                    ),
                    Text("1 Time(s)", style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold), textScaler: TextScaler.linear(0.9),)
                  ],
                ),
              ),
              SizedBox(
                width: 10,
              ),
              SizedBox(
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Interval Between Each Word", textScaler: TextScaler.linear(0.7),style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold),),
                    SizedBox(
                      height: 10,
                    ),
                    Text("5 Sec(s)", textAlign: TextAlign.start, style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold), textScaler: TextScaler.linear(0.9),)
                  ],
                ),
              ),
              SizedBox(
                width: 10,
              ),
              SizedBox(
                width: 120,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Navigation Type", textScaler: TextScaler.linear(0.7),style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold),),
                    SizedBox(
                      height: 10,
                    ),
                    Text("All", textAlign: TextAlign.start, style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold), textScaler: TextScaler.linear(0.9),)
                  ],
                ),
              ),
            ],
          )
                  ],
                ),
              ),
              SizedBox(
                height: 500,
                child: Column(
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                                height: 100,
                                width: 400,
                                decoration: BoxDecoration(
                    border: Border.all(color: Color.fromARGB(255, 204, 204, 204)),
                    borderRadius: BorderRadius.circular(20),
                    color: Color(0xffF8F9FA)
                                ),
                                child: Row(
                    children: [
                      SizedBox(
                        width: 15,
                      ),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Word", textScaler: TextScaler.linear(1.3),style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.start,),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Text("${wordData["word"]}", textScaler: TextScaler.linear(1.1),)
                                ],
                              ),
                              SizedBox(
                                width: 130,
                              ),
                              TextButton(onPressed: (){
                          ttsService.speak("${wordData["word"]}");
                        }, child: Text("Spell it out", style: TextStyle(color: Themecolor.primaryColorPurple),),)
                        ],
                      ),
                    ],
                                ),
                              ),
                              SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 25,
                        ),
                        Text("Select any one:", style: TextStyle(color: Themecolor.greyText),),
                      ],
                    ),
                    SizedBox(
                      width: 400,
                      height: 340,
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  return OptionsWidget(
                    label: options[index]["meanings"]!,
                    isCorrect: options[index]["isCorrect"] == "true",
                    onOptionSelected: () {
                      _handleOptionSelection(
                        context,
                        options[index]["isCorrect"] == "true",
                        wordData["word"],
                        wordData["meanings"]
                      );
                    },
                    correctAnswer: widget.correctAnswer,
                  );
                },
              ),
            ),
                    
                  ],
                ),
              ),
          SizedBox(
            height: 10,
          ),
          Row(
            children: [
              TextButton(onPressed: (){
                _handleSkip(context, widget.currentIndex);
              }, child: Text("Skip")),
            ],
          ),
              InkWell(
  onTap: () {
    // Show the confirmation dialog when tapped
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Exit'),
          content: Text('Are you sure you want to exit?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                // If user taps 'No', close the dialog
                Navigator.of(context).pop();
              },
              child: Text('No'),
            ),
            TextButton(
              onPressed: () {
              },
              child: Text('Yes'),
            ),
          ],
        );
      },
    );
  },
  child: Container(
    width: 400,
    height: 50,
    child: Center(
      child: Text(
        "Exit",
        style: TextStyle(
          color: Themecolor.primaryColorPurple,
        ),
        textAlign: TextAlign.center,
      ),
    ),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        width: 2,
        color: Themecolor.primaryColorPurple,
      ),
    ),
  ),
)

            ],
          ),
        ),
      );
  }

  void _handleSkip(BuildContext context, int currentIndex) {
  if (currentIndex + 1 < widget.wordList.length) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => WordListPracticePage(
          currentIndex: currentIndex + 1,
          wordList: widget.wordList,
        ),
      ),
    );
  } else {
    // Handle end of the word list if skipping the last word
    Navigator.of(context).pop();
  }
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

    // Add incorrect meaningss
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

    // Shuffle all options
    options.shuffle(random);
    return options;
  }

void _handleOptionSelection(BuildContext context, bool isCorrect, String? word, String? meanings, ) async{
  setState(() {
    widget.correctAnswer=true;
    
  });
  if(!isCorrect){
    ttsService.speak("${word} means ${meanings}");
    await Future.delayed(Duration(seconds:2, milliseconds: 500));
  }
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return _AnimatedCircleDialog(isCorrect: isCorrect);
    },
  ).then((_) {
    
    _navigateToNextWord(context); // Navigate to the next word after the animation
  });

}

  void _navigateToNextWord(BuildContext context) {
    if (widget.currentIndex + 1 < widget.wordList.length) {
      setState(() {
        widget.currentIndex++;
      });
  }
}
}


class OptionsWidget extends StatelessWidget {
  final String label;
  final VoidCallback onOptionSelected;
  final bool isCorrect;
  bool? correctAnswer;
  OptionsWidget({
    super.key,
    required this.label,
    required this.onOptionSelected,
    required this.isCorrect,
    required this.correctAnswer,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 15,
        ),
        InkWell(
          onTap: onOptionSelected,
          child: Container(
                                width: 400,
                                padding: EdgeInsets.only(bottom: 10, top: 15),
                                decoration: BoxDecoration(
                    border: Border.all(color: (correctAnswer?? false)?isCorrect?Themecolor.green:Color.fromARGB(0, 90, 90, 90):Color.fromARGB(0, 90, 90, 90)),
                    borderRadius: BorderRadius.circular(20),
                    color: Themecolor.white
                                ),
                                child: Row(
                    children: [
                      SizedBox(
                        width: 15,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 350,
                                child: Text("${label}", textScaler: TextScaler.linear(1.1),))
                            ],
                          ),
                    ],
                                ),
                              ),
        ),
      ],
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
        _opacity = 1.0; // Start fade-in animation
      });
    });

    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _opacity = 0.0; // Start fade-out animation
      });
    });

    Future.delayed(Duration(seconds: 1), () {
      Navigator.of(context).pop(); // Close the dialog
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: Duration(milliseconds: 100),
        child: Lottie.asset(widget.isCorrect?'assets/success_animation.json':"assets/failure_animation.json", height: 200)
      ),
    );
  }
  
}
