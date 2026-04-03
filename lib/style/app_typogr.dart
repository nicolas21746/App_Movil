import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle mono({double size = 13, Color color = AppColors.textPrimary, FontWeight weight = FontWeight.normal}) {
    return GoogleFonts.dmMono(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: 1.5,
    );
  }

  static TextStyle title({double size = 16, FontWeight weight = FontWeight.w700, Color color = AppColors.textPrimary}) {
    return GoogleFonts.syne(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }
}