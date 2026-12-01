import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'views/home_view.dart';

void main() {
  runApp(const PatunganYukApp());
}

class PatunganYukApp extends StatelessWidget {
  const PatunganYukApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatunganYuk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryGreen,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          primary: AppColors.primaryGreen,
        ),
        useMaterial3: true,
      ),
      home: const HomeView(),
    );
  }
}
