import 'package:flutter/material.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/tts.dart';


class WordListReviewPage extends StatefulWidget {
  WordListReviewPage({super.key,
  required this.db,
  required this.setNumber,
  required this.currentIndex,
  required this.wordList
  });
  WordDatabase db;
  int setNumber;
  int currentIndex;
  final List<Map<String, String>> wordList;

  @override
  State<WordListReviewPage> createState() => _WordListReviewPageState();
}

class _WordListReviewPageState extends State<WordListReviewPage> {
  final TTSService ttsService = TTSService();
  @override
  Widget build(BuildContext context) {
    final wordData = widget.wordList[widget.currentIndex];
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Themecolor.white
        ),
        toolbarHeight: 50,
        automaticallyImplyLeading: true,
        backgroundColor: Themecolor.primaryColorPurple,
        title: Text("Word List Review", style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold), 
        )
      ),
        body: Container(
          color: Themecolor.white,
          child: Column(
            children: [
              Container(
                height: 190,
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
                        print(widget.wordList);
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
                height: 420,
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
                    Container(
                      padding: EdgeInsets.only(bottom: 10, top: 15),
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Meanings", textScaler: TextScaler.linear(1.3),style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.start,),
                              SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                width: 350,
                                child: Text("${wordData["meanings"]!.trim()}", textScaler: TextScaler.linear(1.1),))
                            ],
                          ),
                    ],
                                ),
                              ),
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                                width: 400,
                                padding: EdgeInsets.only(bottom: 10, top: 15),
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Notes", textScaler: TextScaler.linear(1.3),style: TextStyle(fontWeight: FontWeight.bold),textAlign: TextAlign.start,),
                              SizedBox(
                                height: 10,
                              ),
                              SizedBox(
                                width: 350,
                                child: Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor  Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor ", textScaler: TextScaler.linear(1.1),))
                            ],
                          ),
                    ],
                                ),
                              ),
                  ],
                ),
              ),
          SizedBox(
            height: 90,
          ),
              Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap:() {

                        },
                        child: Container(
                          width: 200,
                          height: 50,
                          child: Center(child: Text("Cancel", style: TextStyle(color: Themecolor.primaryColorPurple,), textAlign: TextAlign.center,)),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              width: 2,
                              color: Themecolor.primaryColorPurple, 
                            )
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      InkWell(
                        onTap:() {
                          _navigateToNextWord(context);
                        },
                        child: Container(
                          width: 200,
                          height: 50,
                          child: Center(child: Text("Next", style: TextStyle(color: Themecolor.white,), textAlign: TextAlign.center,)),
                          decoration: BoxDecoration(
                            color: Themecolor.primaryColorPurple,
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ],
                  )
            ],
          ),
        ),
      );
  }

    void _navigateToNextWord(BuildContext context) {
    if (widget.currentIndex + 1 < widget.wordList.length) {
      setState(() {
        widget.currentIndex++;
      });
  }
}
}