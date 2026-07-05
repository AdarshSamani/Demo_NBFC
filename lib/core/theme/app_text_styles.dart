import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  static final display = GoogleFonts.nunito(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static final h1 = GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w700);
  static final h2 = GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700);
  static final h3 = GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600);
  static final body1 = GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w400);
  static final body2 = GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w400);
  static final caption = GoogleFonts.nunito(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static final navLabel = GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w500);
  static final button = GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700);
}
