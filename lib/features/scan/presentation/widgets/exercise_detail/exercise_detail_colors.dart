import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';

/// Light/dark palette shared by every exercise-detail widget.
class ExerciseDetailColors {
  const ExerciseDetailColors._(this.isDark);

  factory ExerciseDetailColors.of(BuildContext context) =>
      ExerciseDetailColors._(Theme.of(context).brightness == Brightness.dark);

  final bool isDark;

  // Previous palette (blue/navy) is commented out above each new value.
  // static const Color primary = Color(0xFF1074DC);
  static const Color primary = AppColors.primaryColor;

  // Color get background =>
  //     isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F9FE);
  Color get background => isDark ? AppColors.darkBg : AppColors.lightBackground;
  // Color get card => isDark ? const Color(0xFF131C2B) : Colors.white;
  Color get card => isDark ? AppColors.darkCard : AppColors.lightBackground;
  // Color get cardAlt =>
  //     isDark ? const Color(0xFF1A273D) : const Color(0xFFEFF5FC);
  Color get cardAlt =>
      isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface;
  // Color get inputFill =>
  //     isDark ? const Color(0xFF0E1624) : const Color(0xFFF6F9FE);
  Color get inputFill =>
      isDark ? AppColors.darkSurface : AppColors.lightSurface;
  // Color get border =>
  //     isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  // Color get title => isDark ? Colors.white : const Color(0xFF0B2253);
  Color get title => isDark ? AppColors.darkText : AppColors.lightText;
  // Color get muted =>
  //     isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);
  Color get muted =>
      isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

  /// Text/icons on a surface: black in light mode, yellow in dark mode.
  Color get accent => isDark ? primary : AppColors.lightText;
  Color get primarySoft => primary.withValues(alpha: isDark ? 0.18 : 0.00);

  // Color difficultyColor(String level) {
  //   switch (level.trim().toLowerCase()) {
  //     case 'beginner':
  //     case 'easy':
  //       return const Color(0xFF1FA971);
  //     case 'intermediate':
  //     case 'medium':
  //       return const Color(0xFFE59A12);
  //     case 'hard':
  //     case 'advanced':
  //       return const Color(0xFFE0483E);
  //     default:
  //       return primary;
  //   }
  // }
}
