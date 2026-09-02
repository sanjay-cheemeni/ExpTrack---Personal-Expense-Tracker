import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract class AppTextStyles {
  static final headingLarge = GoogleFonts.spaceMono(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final headingMedium = GoogleFonts.spaceMono(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final bodyLarge = GoogleFonts.spaceMono(
    fontSize: 16,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
  );

  static final bodyMedium = GoogleFonts.spaceMono(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static final label = GoogleFonts.spaceMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

static final labelSmall = GoogleFonts.spaceMono(
    fontSize: 8,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  static final displayMedium = GoogleFonts.spaceMono();

}