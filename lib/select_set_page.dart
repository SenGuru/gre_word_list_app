import 'package:flutter/material.dart';
import 'package:gre_word_list_app/account_selection_second.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:gre_word_list_app/word_list_review_page.dart';


class SelectSetPage extends StatelessWidget {
  const SelectSetPage({super.key, required this.db});
  final WordDatabase db;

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
                        value: 1/5,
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
                height: 630,
                child: ListView.builder(itemCount:10,itemBuilder:(context, index,) => TotalLeftWidget(number:index, db: db,),),),

            ],
          ),
        ),
      );
  }
}


class TotalLeftWidget extends StatelessWidget {
  TotalLeftWidget({
    super.key,
    required this.number,
    required this.db,
  });

  final int number;
  final WordDatabase db;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 15),
        InkWell(
          onTap: () async{
            final wordList= await db.getWordsBySet(number+1);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => WordListReviewPage(db:db, setNumber:number, currentIndex: 0, wordList: wordList,),
              ),
            );
          },
          child: Container(
            height: 135,
            width: 400,
            decoration: BoxDecoration(
              border: Border.all(color: Themecolor.borderColor),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    const SizedBox(width: 30),
                    Text(
                      "${number + 1}. Words Selection",
                      textScaleFactor: 1.2,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 350,
                  height: 30,
                  child: Divider(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildInfoColumn("Set", "${number + 1}"),
                    FutureBuilder<int>(
                      future: db.getRemainingWordsInSetCount(number + 1),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return _buildInfoColumn("Finished", "...");
                        } else if (snapshot.hasError) {
                          return _buildInfoColumn("Finished", "Error");
                        } else if (snapshot.hasData) {
                          return _buildInfoColumn("Finished", "${snapshot.data}");
                        } else {
                          return _buildInfoColumn("Finished", "N/A");
                        }
                      },
                    ),
                    FutureBuilder<int>(
                      future: db.getFinishedWordsInSetCount(number + 1),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return _buildInfoColumn("Left", "...");
                        } else if (snapshot.hasError) {
                          return _buildInfoColumn("Left", "Error");
                        } else if (snapshot.hasData) {
                          return _buildInfoColumn("Left", "${snapshot.data}");
                        } else {
                          return _buildInfoColumn("Left", "N/A");
                        }
                      },
                    ),
                    FutureBuilder<int>(
                      future: db.getWordCountInSet(number + 1),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return _buildInfoColumn("Total", "...");
                        } else if (snapshot.hasError) {
                          return _buildInfoColumn("Total", "Error");
                        } else if (snapshot.hasData) {
                          return _buildInfoColumn("Total", "${snapshot.data}");
                        } else {
                          return _buildInfoColumn("Total", "N/A");
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Color(0xff848484))),
        Text(value),
      ],
    );
  }
}


/*Container(
                height: 300,
                width: 400,
                decoration: BoxDecoration(
                  border: Border.all(color: Themecolor.borderColor),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OptionsWidget(),
                        OptionsWidget(),
                        OptionsWidget(),
                        OptionsWidget(),
                      ],
                    ),
                    SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OptionsWidget(),
                        OptionsWidget(),
                        OptionsWidget(),
                        OptionsWidget(),
                      ],
                    )
                  ],
                ),
              )
              */