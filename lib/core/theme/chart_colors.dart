import 'package:flutter/material.dart';

const List<Color> chartPalette = [
  Color(0xFF1E88E5),
  Color(0xFFE53935),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00ACC1),
  Color(0xFFFDD835),
  Color(0xFF6D4C41),
];

Color colorForSeed(int? seed) {
  if (seed == null) return chartPalette[0];
  return chartPalette[seed.abs() % chartPalette.length];
}