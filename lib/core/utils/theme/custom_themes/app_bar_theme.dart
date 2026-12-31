// ignore_for_file: camel_case_types

import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class App_BarTheme {
  App_BarTheme._();

  static const AppBarTheme lightAppBarTheme = AppBarTheme(
    foregroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    backgroundColor: AppColors.lightBackground,
    iconTheme: IconThemeData(color: AppColors.lightText),

    titleTextStyle: TextStyle(
      color: AppColors.lightText,
      fontSize: 20.0,
      fontWeight: FontWeight.bold,
    ),
    actionsIconTheme: IconThemeData(color: AppColors.lightText),
    centerTitle: true,
    systemOverlayStyle:
        SystemUiOverlayStyle.dark, // Control status bar color and icons
  );

  static final AppBarTheme darkAppBarTheme = AppBarTheme(
    foregroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    backgroundColor: AppColors.darkCard,
    iconTheme: const IconThemeData(color: AppColors.darkText),
    titleTextStyle: const TextStyle(
      color: AppColors.darkText,
      fontSize: 20.0,
      fontWeight: FontWeight.bold,
    ),
    actionsIconTheme: const IconThemeData(color: AppColors.darkText),
    centerTitle: true,
    systemOverlayStyle:
        SystemUiOverlayStyle.light, // Control status bar color and icons
  );
}
