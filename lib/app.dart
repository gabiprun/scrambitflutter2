import 'package:flutter/material.dart';
import 'package:scrambitflutter2/screens/main_screen.dart';
import 'package:scrambitflutter2/screens/registration_screen.dart';
import 'package:scrambitflutter2/screens/room_detail_screen.dart';

class ChessApp extends StatelessWidget {
  ChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scrambit Flutter 2',
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        brightness: Brightness.light,
      ),
      initialRoute: '/registration',
      routes: {
        '/registration': (context) => RegistrationScreen(),
        '/main-screen': (context) => MainScreen(),
      },
    );
  }
}
