import 'package:flutter/material.dart';
import 'package:tech_events_hub/screens/splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tech-Events Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50], // Màu nền nhẹ cho toàn app
        useMaterial3: false, // Dùng style cũ cho dễ control BottomBar
      ),
      home: SplashScreen(),
    );
  }
}