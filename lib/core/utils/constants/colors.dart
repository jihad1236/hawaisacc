import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Every colour in the app comes from this file. Change a value here and it
/// changes everywhere, in light mode and dark mode.
///
/// Sections:
///   1. Brand            - used in both modes
///   2. Light mode       - light* names
///   3. Dark mode        - dark* names
///   4. Black cards      - panels that stay black (light mode design)
///   5. Status, neutrals, overlays, decorative
class AppColors {
  AppColors._();

  // ═══ 1. Brand (both modes) ═══════════════════════════════════════════
  // static const Color primaryColor = Color(0xFF1074DC);
  static const Color primaryColor = Color(0xFFFFC700); // main yellow
  static const Color primaryLight = Color(0xFFFFD84D); // button gradient top
  static const Color primaryPale = Color(0xFFFFE58A);
  // static const Color cyanLight = Color(0xFFE0EEFC);
  static const Color primarySoft = Color(0xFFFFF4CC); // pale yellow background
  static const Color onPrimary = Color(0xFF111111); // text/icons on yellow

  // ═══ 2. Light mode ═══════════════════════════════════════════════════
  // static const Color paleBlueBg = Color(0xFFF6F9FE);
  static const Color lightBackground = Color(0xFFFFFFFF); // page and cards
  static const Color lightSurface = Color(0xFFF6F6F6); // grey card, input fill
  // static const Color paleBlueBorder = Color(0xFFDCE8F8);
  static const Color lightBorder = Color(0xFFE8E8E8); // borders, dividers
  static const Color lightDisabled = Color(0xFFBDBDBD);
  // static const Color navy = Color(0xFF0B2253);
  static const Color lightText = Color(0xFF111111); // main text
  // static const Color mutedNavy = Color(0xFF475B7D);
  static const Color lightTextMuted = Color(0xFF555555); // secondary text
  static const Color lightTextSubtle = Color(0xFF808080); // hints

  // ═══ 3. Dark mode ════════════════════════════════════════════════════
  // static const Color darkBg = Color(0xFF0A0F1A);
  static const Color darkBg = Color(0xFF0A0A0A); // page
  static const Color darkPureBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF121212); // bars, input fill
  // static const Color darkCard = Color(0xFF131C2B);
  static const Color darkCard = Color(0xFF1A1A1A); // cards
  static const Color darkSurfaceAlt = Color(0xFF222222); // raised items
  // static const Color darkBorder = Color(0xFF23324B);
  static const Color darkBorder = Color(0xFF2C2C2C);
  static const Color darkBorderStrong = Color(0xFF383838);
  static const Color darkText = Color(0xFFFFFFFF); // main text
  static const Color darkTextSoft = Color(0xFFF5F5F5);
  // static const Color darkMuted = Color(0xFF9FB0CA);
  static const Color darkTextMuted = Color(0xFFA6A6A6); // secondary text
  static const Color darkTextSubtle = Color(0xFF8A8A8A); // hints

  // ═══ 4. Black cards (bottom bar, tabs, activity cards) ═══════════════
  static const Color lightPanel = Color(0xFF111111); // card in light mode
  static const Color onPanel = Color(0xFFFFFFFF); // text on black card
  static const Color onPanelMuted = Color(0xFFD6D6D6);

  // ═══ 5. Status ═══════════════════════════════════════════════════════
  static const Color red = Color(0xFFF44336);
  static const Color redLight = Color(0xFFFF8A80);
  static const Color errorSoft = Color(0xFFFFECEC);
  static const Color errorSoftDark = Color(0xFF3B1D1D);
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF0D6E48);
  static const Color successSoft = Color(0xFFE8F5E9);
  static const Color successSoftDark = Color(0xFF10382B);
  static const Color orange = Color(0xFFFF9800);

  // ─── Neutrals ────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white54 = Color(0x8AFFFFFF);
  static const Color white38 = Color(0x62FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color black = Color(0xFF1A1A1A);
  static const Color pureBlack = Color(0xFF000000);
  static const Color black26 = Color(0x42000000);
  static const Color grey = Color(0xFF9E9E9E);

  // ─── Shadows and overlays ────────────────────────────────────────────
  static const Color scrim = Color(0x8C000000);
  static const Color shadow = Color(0x40000000);
  static const Color shadowStrong = Color(0x5E000000);
  static const Color overlay = Color(0xA6000000);
  static const Color overlayStrong = Color(0xBF000000);
  static const Color overlayInk = Color(0xCC111111);

  // ─── Decorative ──────────────────────────────────────────────────────
  static const Color googleBlue = Color(0xFF4285F4); // Google logo only
  static const Color purple = Color(0xFF7A5AF8);
  static const Color purpleDark = Color(0xFF581C87);
  static const Color purpleDeep = Color(0xFF3B0764);
  static const Color indigo = Color(0xFF5B62E8);
  static const Color indigoLight = Color(0xFF5B8DEF);
  static const Color brown = Color(0xFF8B7355);
  static const Color brownDark = Color(0xFF7C2D12);
  static const Color brownDeep = Color(0xFF451A03);
  static const Color beige = Color(0xFFE8DDD2);
  static const Color peach = Color(0xFFFFC5B2);

  // ═══ Follow the current theme automatically ══════════════════════════
  /// Highlighted text/icons: black in light mode, yellow in dark mode.
  static Color get accent => Get.isDarkMode ? primaryColor : onPrimary;
  static Color get secondaryColor =>
      Get.isDarkMode ? darkTextMuted : lightText;
  static Color get blackColor => Get.isDarkMode ? darkText : lightText;
  static Color get whiteColor => Get.isDarkMode ? darkBg : lightBackground;

  // ═══ Older names, kept so existing code still works ══════════════════
  static const Color cyanBlue = primaryColor;
  static const Color cyanLight = primarySoft;
  static const Color navy = lightText;
  static const Color mutedNavy = lightTextMuted;
  static const Color paleBlueBg = lightSurface;
  static const Color paleBlueCard = lightSurface;
  static const Color paleBlueBorder = lightBorder;
  static const Color greyColor = lightSurface;
  static const Color darkMuted = darkTextMuted;
  static const Color darkButtonColor = lightPanel;
}
