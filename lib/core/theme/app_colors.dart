import 'package:flutter/material.dart';

abstract class AppColors {
  static const primary = Color.fromARGB(255, 14, 55, 189);
  static const background = Color(0xFFF8FAFC);
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const error = Color(0xFFDC2626);
  static const secondary = Color.fromARGB(255, 21, 52, 119);

  static Color primaryBackground = primary.withOpacity(.1);

  static const bottomNavBarColor = Color.fromARGB(255, 99, 116, 151);
  static const bottomNavbarBackgroundColor = Color.fromARGB(255, 21, 52, 119);
  static const bottomNavbarActiveColor = Color.fromARGB(255, 255, 255, 255);
  static const bottomNavbarInActiveColor = Color.fromARGB(255, 111, 139, 201);
}
