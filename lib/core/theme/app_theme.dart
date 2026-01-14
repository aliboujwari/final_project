import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

// فئة سمة التطبيق (AppTheme) - مسؤولة عن تعريف المظهر العام (الفاتح والداكن)
class AppTheme {
  // الحصول على السمة الفاتحة (Light Theme)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true, // استخدام تصميم Material 3 الحديث
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.outfitTextTheme(), // استخدام خط Outfit من Google Fonts
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.grey[100],
      ),
    );
  }

  // الحصول على السمة الداكنة (Dark Theme)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background, // تعيين لون خلفية الشاشة
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: AppColors.surface,
      ),
    );
  }
}
