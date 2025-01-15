import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gre_word_list_app/OptionsPage.dart';
import 'package:gre_word_list_app/SharedPrefs.dart';
import 'package:gre_word_list_app/account_selection_first.dart';
import 'package:gre_word_list_app/database_helper.dart';
import 'package:gre_word_list_app/select_set_page.dart';
import 'package:gre_word_list_app/themecolor.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    final textTheme = Theme.of(context).textTheme;
    return MaterialApp(
      color: Themecolor.white,
      theme: ThemeData(
    textTheme: GoogleFonts.poppinsTextTheme(textTheme).copyWith(
      bodyMedium: GoogleFonts.poppins(textStyle: textTheme.bodyMedium),
    ),
  ),
      title: 'Flutter Demo',
      home: Scaffold(
        body: Container(
          color: Themecolor.white,
          child: Column(
            children: [
              Container(
                height: 300,
                color: Themecolor.primaryColorPurple,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    
                    SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Builder(
                        builder: (BuildContext innerContext) {
                          return InkWell(
                            onTap: () async {
                              Navigator.of(innerContext).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AccountSelectionFirstStage(db:db),
                                ),
                              );
final word = await db.getWord(2);


                              print("Helleoe world");

                              
                            },
                            child: const CircleAvatar(radius: 30),
                          );
                        },
                      ),
                        SizedBox(
                          width: 10,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Hello, Guru", style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.bold),textScaler: TextScaler.linear(1.7),),
                            Text("Level One, Beginner", style: TextStyle(color: Themecolor.white, fontWeight: FontWeight.w600),textScaler: TextScaler.linear(0.9),)
                          ],
                        ),
                        SizedBox(
                          width: 150,
                        ),
                        CircleAvatar(
                          radius: 20,
                          child: Icon(Icons.notifications, size: 25, color: Themecolor.primaryColorPurple,),
                          backgroundColor: Themecolor.white,
                        )
                        
                      ],
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    Container(
                      height: 90,
                      width: 400,
                      decoration: BoxDecoration(
                        color: Themecolor.white,
                        borderRadius: BorderRadius.circular(20)
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Recent Quiz", style: TextStyle(fontWeight: FontWeight.bold),),
                              SizedBox(
                                height: 10,
                              ),
                              Row(
                                children: [
                                  Container(
                                    height: 20,
                                    width: 20,
                                    child: Image(image: AssetImage("assets/math_formula_icon.png"),height: 2,),
                                    padding: EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Themecolor.primaryColorPurple,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text("A Basic Math Quiz", textScaler: TextScaler.linear(1.3),style: TextStyle(color: Themecolor.primaryColorPurple, fontWeight: FontWeight.bold),)
                                ],
                              )
                            ],
                          ),

                        ],
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              SizedBox(
                height: 90,
                width: 400,
                child: Text("Category", textScaler: TextScaler.linear(1.3),style: TextStyle(fontWeight: FontWeight.bold),),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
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
                        OptionsWidget(db:db,),
                        RedirectToOptionsWidget(db: db,),
                        RedirectToPracticeWidget(db: db),
                      ],
                    ),
                    SizedBox(
                      height: 50,
                    ),
                  ],
                ),
              )
              
            ],
          ),
        ),
      )
    );
  }
}

class OptionsWidget extends StatelessWidget {
  OptionsWidget({
    super.key,
    required this.db
  });
  WordDatabase db;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: (){
            Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => SelectSetPage(
        db: db,
      ),
    ),
  );
          },
          child: Container(
            height: 60,
            width: 60,
            child: SizedBox(
              height: 10,
              child: Image(image: AssetImage("assets/mag_glass_icon.png",),)),
            decoration: BoxDecoration(
              color: Themecolor.white,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Themecolor.borderColor)
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(child: Text("Word List Review", textAlign: TextAlign.center, textScaler: TextScaler.linear(1),)))
      ],
    );
  }
}

class RedirectToOptionsWidget extends StatelessWidget {
  RedirectToOptionsWidget({
    super.key,
    required this.db
  });
  WordDatabase db;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: (){
            Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => OptionsPage(
      ),
    ),
  );
          },
          child: Container(
            height: 60,
            width: 60,
            child: SizedBox(
              height: 10,
              child: Image(image: AssetImage("assets/mag_glass_icon.png",),)),
            decoration: BoxDecoration(
              color: Themecolor.white,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Themecolor.borderColor)
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(child: Text("Options    ___", textAlign: TextAlign.center, textScaler: TextScaler.linear(1),)))
      ],
    );
  }
}
class RedirectToPracticeWidget extends StatelessWidget {
  RedirectToPracticeWidget({
    super.key,
    required this.db
  });
  WordDatabase db;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: (){
            print(SharedPrefsHelper.getInt("time_interval"));
            Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AccountSelectionFirstStage(db:db),
                                ),
                              );
        
          },
          child: Container(
            height: 60,
            width: 60,
            child: SizedBox(
              height: 10,
              child: Image(image: AssetImage("assets/mag_glass_icon.png",),)),
            decoration: BoxDecoration(
              color: Themecolor.white,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Themecolor.borderColor)
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(child: Text("Word List Practice", textAlign: TextAlign.center, textScaler: TextScaler.linear(1),)))
      ],
    );
  }
}