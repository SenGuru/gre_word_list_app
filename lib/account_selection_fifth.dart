import 'package:flutter/material.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/main.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/word_list_practice_page.dart';


class AccountSelectionFifthStage extends StatelessWidget {
  AccountSelectionFifthStage({super.key,
    required this.listOrder,
    required this.difficultyLevel,
    required this.wordlistType,
    required this.db,
    required this.setNumber,

  });
  String listOrder;
  String difficultyLevel;
  String wordlistType;
  WordDatabase db;
  int setNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Themecolor.white
        ),
        toolbarHeight: 50,
        backgroundColor: Themecolor.primaryColorPurple,
        title: SizedBox(
                      width: 200,
                      child: LinearProgressIndicator(
                        backgroundColor: Color(0xff0848484),
                        color: Themecolor.orange,
                        value: 5/5,
                        borderRadius: BorderRadius.circular(10),
                        minHeight: 20,
                      ),
                    ),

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
                      height: 30,
                    ),
                    SizedBox(
                      width: 300,
                      child: Text("What type of account would you like to create?", textScaler: TextScaler.linear(1.5), style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold,),textAlign: TextAlign.center,)),
                    SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: 300,
                      child: Text("You can skip if you're not sure", textScaler: TextScaler.linear(0.8), style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold,),textAlign: TextAlign.center,)),
                  ],
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Text("Words Selector", textScaler: TextScaler.linear(1.2),style: TextStyle(fontWeight: FontWeight.bold),),
              SizedBox(
                height: 5,
              ),
              Text("Finish", textScaler: TextScaler.linear(0.9),),
              Image(image: AssetImage("assets/completed_image.png"), height: 300,),
              SizedBox(
                height: 10,
              ),
              SizedBox(
                width: 200,
                child: Text("You are done with the selection", textAlign: TextAlign.center,style: TextStyle(fontWeight: FontWeight.bold),textScaler: TextScaler.linear(1.3),),
              ),
              SizedBox(
                height: 10,
              ),
              Text("Click the Finish button to proceed", textScaler: TextScaler.linear(0.9),),
              SizedBox(
                height: 50,
              ),
              Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap:() async{
                          print(await db.getWordCountInSet(setNumber));
                          print(setNumber);
                        },
                        child: Container(
                          width: 200,
                          height: 50,
                          child: Center(child: Text("Caencel", style: TextStyle(color: Themecolor.primaryColorPurple,), textAlign: TextAlign.center,)),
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
                        onTap: () async {
  final wordList = await db.getWordsBySet(setNumber+1);
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => WordListPracticePage(
        db: db,
        currentIndex: 0,
        wordList: wordList,
      ),
    ),
  );
},


                        child: Container(
                          width: 200,
                          height: 50,
                          child: Center(child: Text("Finish", style: TextStyle(color: Themecolor.white,), textAlign: TextAlign.center,)),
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
}

