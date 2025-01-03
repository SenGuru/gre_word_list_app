import 'package:flutter/material.dart';
import 'package:gre_word_list_app/account_selection_fifth.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';


class AccountSelectionFourthStage extends StatelessWidget {
  AccountSelectionFourthStage({super.key,
  required this.difficultyLevel,
    required this.wordlistType,
    required this.db,
    required this.setNumber,
  });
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
                        value: 4/5,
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
              Text("Wordlist Choice", textScaler: TextScaler.linear(0.9),),
              SizedBox(
                height: 500,
                child: ListView(children: [
                  OrderSelectorWidget(label: "Ascending Order", db:db, difficultyLevel:difficultyLevel, wordlistType:wordlistType, setNumber:setNumber),
                  OrderSelectorWidget(label: "Descending Order", db:db, difficultyLevel:difficultyLevel, wordlistType:wordlistType, setNumber:setNumber),
                  OrderSelectorWidget(label: "Random", db:db, difficultyLevel:difficultyLevel, wordlistType:wordlistType, setNumber:setNumber),
                ] )),

            ],
          ),
        ),
      );
  }
}


class OrderSelectorWidget extends StatelessWidget {
   OrderSelectorWidget({
    required this.label,
    super.key,
    required this.difficultyLevel,
    required this.wordlistType,
    required this.db,
    required this.setNumber,

  });
  String label;
  String difficultyLevel;
  String wordlistType;
  WordDatabase db;
  int setNumber;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 15,
        ),
        InkWell(
          onTap: () {
            Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AccountSelectionFifthStage(listOrder:label, difficultyLevel:difficultyLevel, wordlistType:wordlistType, db:db, setNumber:setNumber ),
                                ),
                              );
          },
          child: Container(
            alignment: Alignment.center,
            height: 60,
            width: 400,
            decoration: BoxDecoration(
              border: Border.all(color: Themecolor.borderColor),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("${label} List", textScaler: TextScaler.linear(1.2),style: TextStyle(fontWeight: FontWeight.bold),),
                  ],
                ),
          ),
        ),
      ],
    );
  }
}
