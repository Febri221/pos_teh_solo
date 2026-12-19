import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  static final ThemeData light = ThemeData(
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF1E6B45),
      onPrimary: Colors.white,
      secondary: Color(0xFF795548),
      onSecondary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Color(0xFFFBFCFA),
      surfaceContainerLowest: Colors.white,
      surfaceContainer: Color(0xFFF0EDE5),
      surfaceContainerHigh: Color(0xFFEDF4ED),
      surfaceContainerHighest: Color(0xFFEDF4ED),
      onSurface: Color(0xFF3E2723),
      onSurfaceVariant: Color(0xFF57534E),
      outline: Color(0xFFE9E8E2),
      outlineVariant: Color(0xFFE9E8E2),
    ),
    scaffoldBackgroundColor: const Color(0xFFFBFCFA),
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    fontFamilyFallback: const ['DM Sans'],
    textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: const Color(0xFF3E2723),
      displayColor: const Color(0xFF3E2723),
    ),
    useMaterial3: true,
  );
}
