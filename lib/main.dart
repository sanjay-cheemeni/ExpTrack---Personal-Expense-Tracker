import 'package:expence_tracker/core/theme/app_theme.dart';
import 'package:expence_tracker/screens/expense/add_expence_screen.dart';
import 'package:expence_tracker/screens/bottom_navigation.dart';
import 'package:expence_tracker/screens/dashboard/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp( ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.light,
      home: BottomNavigation()
    );
  }
}
