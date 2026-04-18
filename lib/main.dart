import 'package:flutter/material.dart';
import 'splash_page.dart';

void main() {
  runApp(const ChillStudyApp());
}

class ChillStudyApp extends StatelessWidget {
  const ChillStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChillStudy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashPage(), // SplashScreen başlangıç sayfası
    );
  }
}
