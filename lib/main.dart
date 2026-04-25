import 'package:flutter/material.dart';

import 'ds/app_colors.dart';

void main() {
  runApp(const GameKnifeThrowApp());
}

class GameKnifeThrowApp extends StatelessWidget {
  const GameKnifeThrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knife Throw',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Knife Throw — building...',
            style: TextStyle(color: AppColors.text, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
