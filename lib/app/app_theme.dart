import 'package:flutter/material.dart';

/// 颜色、字体、尺寸全部抽离常量，禁止硬编码 Colors.red/20（规范第九条）
class AppColors {
  static const Color primary = Color(0xFFE64962);
  static const Color textPrimary = Color(0xFF222222);
  static const Color textSecondary = Color(0xFF777777);
  static const Color bgPage = Color(0xFFF4F4F6);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color surface = Color(0xFFF1F1F3);
  static const Color mask = Color(0x73000000);
}

/// 字体尺寸（sp）
class AppFontSize {
  static const double titleLarge = 18;
  static const double titleMedium = 16;
  static const double titleSmall = 15;
  static const double body = 14;
  static const double caption = 13;
  static const double small = 12;
}

/// 间距（dp）
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.bgPage,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: AppFontSize.titleLarge,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        titleMedium: TextStyle(
          fontSize: AppFontSize.titleMedium,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: AppFontSize.body,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: AppFontSize.caption,
          color: AppColors.textSecondary,
        ),
      ),
      dividerColor: AppColors.divider,
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    );
  }
}
