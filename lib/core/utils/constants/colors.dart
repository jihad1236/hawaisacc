import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppColors {
  AppColors._();

  // Brand Colors (HYKX: White, Pale Blue, Cyan Blue, Navy)
  static const Color primaryColor = Color(0xFF1074DC);
  static const Color cyanBlue = Color(0xFF1074DC);
  static const Color cyanLight = Color(0xFFE0EEFC);
  static const Color navy = Color(0xFF0B2253);
  static const Color mutedNavy = Color(0xFF475B7D);
  static const Color paleBlueBg = Color(0xFFF6F9FE);
  static const Color paleBlueCard = Color(0xFFEFF5FC);
  static const Color paleBlueBorder = Color(0xFFDCE8F8);

  // Dark Surface Palette
  static const Color darkBg = Color(0xFF0A0F1A);
  static const Color darkCard = Color(0xFF131C2B);
  static const Color darkBorder = Color(0xFF23324B);
  static const Color darkMuted = Color(0xFF9FB0CA);

  static Color get secondaryColor =>
      Get.isDarkMode ? darkMuted : navy;
  static Color get blackColor =>
      Get.isDarkMode ? const Color(0xFFFFFFFF) : navy;
  static Color get whiteColor =>
      Get.isDarkMode ? darkBg : const Color(0xFFFFFFFF);

  // Background/Surface Colors
  static const Color greyColor = Color(0xFFEFF5FC);
  static const Color darkButtonColor = Color(0xFF0B2253);

  // Static Constants (for const themes)
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1A1A);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color red = Color(0xFFF44336);
  static const Color orange = Color(0xFFFF9800);
}
