import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:todo_list/data/data.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:todo_list/data/repo/repository.dart';
import 'package:todo_list/data/source/hive_task_source.dart';
import 'package:todo_list/screens/home/home.dart';

const taskBoxName = "tasks";
Future<void> main() async {
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(PriorityAdapter());
  await Hive.openBox<TaskEntity>(taskBoxName);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(statusBarColor: primaryVariantColor),
  );
  runApp(
    ChangeNotifierProvider<Repository<TaskEntity>>(
      create: (BuildContext context) {
        return Repository<TaskEntity>(HiveTaskDataSource(Hive.box(taskBoxName)));
      },
      child: const MyApp(),
    ),
  );
}

const Color primaryColor = Color(0xff794CFF);
const Color primaryVariantColor = Color.fromARGB(255, 95, 45, 245);
const Color secondaryTextColor = Color(0xffAFBED0);
const Color highPriority = primaryColor;
const Color normalPriority = Color(0xffF09819);
const Color lowPriority = Color(0xff3BE1F1);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final Color primaryTextColor = Color(0xff1D2830);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        inputDecorationTheme: InputDecorationThemeData(
          labelStyle: TextStyle(color: secondaryTextColor),
          iconColor: secondaryTextColor,
          border: InputBorder.none,
        ),
        colorScheme: ColorScheme.light(
          primary: primaryColor,
          onPrimary: Colors.white,
          secondary: primaryColor,
          onSecondary: Colors.white,
          primaryFixed: primaryVariantColor,
          surface: Color(0xffF3F5F8),
          onSurface: primaryTextColor,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          TextTheme(
            headlineSmall: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ),
      ),
      home: HomeScreen(),
    );
  }
}
