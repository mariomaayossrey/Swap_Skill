import 'package:flutter/material.dart';
import 'SplashScreen.dart';

import 'SplashScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("youssef");
    return MaterialApp(
      title: 'SwapSkill',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
