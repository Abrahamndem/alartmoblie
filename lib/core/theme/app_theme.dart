import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.yellow,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.yellow,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkText,
      ),
      textTheme:
          GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyLarge: const TextStyle(color: AppColors.darkText),
        bodyMedium: const TextStyle(color: AppColors.darkText2),
        bodySmall: const TextStyle(color: AppColors.darkText3),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.darkText2),
        titleTextStyle: TextStyle(
          color: AppColors.darkText,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      dividerColor: AppColors.darkBorder,
      cardColor: AppColors.darkSurface,
    );
  }

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: AppColors.yellow,
      colorScheme: const ColorScheme.light(
        primary: AppColors.yellow,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightText,
      ),
      textTheme:
          GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        bodyLarge: const TextStyle(color: AppColors.lightText),
        bodyMedium: const TextStyle(color: AppColors.lightText2),
        bodySmall: const TextStyle(color: AppColors.lightText3),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.lightText2),
        titleTextStyle: TextStyle(
          color: AppColors.lightText,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      dividerColor: AppColors.lightBorder,
      cardColor: AppColors.lightSurface,
    );
  }
}

extension ThemeExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get bg => isDarkMode ? AppColors.darkBg : AppColors.lightBg;
  Color get surface =>
      isDarkMode ? AppColors.darkSurface : AppColors.lightSurface;
  Color get surface2 =>
      isDarkMode ? AppColors.darkSurface2 : AppColors.lightSurface2;
  Color get border => isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;
  Color get text => isDarkMode ? AppColors.darkText : AppColors.lightText;
  Color get text2 => isDarkMode ? AppColors.darkText2 : AppColors.lightText2;
  Color get text3 => isDarkMode ? AppColors.darkText3 : AppColors.lightText3;

  Color get yellowDim =>
      isDarkMode ? AppColors.darkYellowDim : AppColors.lightYellowDim;
  Color get greenDim =>
      isDarkMode ? AppColors.darkGreenDim : AppColors.lightGreenDim;
  Color get redDim => isDarkMode ? AppColors.darkRedDim : AppColors.lightRedDim;

  Color get greyDot =>
      isDarkMode ? AppColors.darkGreyDot : AppColors.lightGreyDot;
}
