import 'package:flutter/material.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';

class AppElevatedButtonTheme {
  AppElevatedButtonTheme._();

  static final ElevatedButtonThemeData lightElevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all(0),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.grey; // Disabled text color
          }
          // return Colors.white; // Default text color
          return AppColors.onPrimary; // Default text color
        },
      ),
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.lightBorder; // Disabled background color
          }
          // return Colors.blue; // Default background color
          return AppColors.primaryColor; // Default background color
        },
      ),
      side: WidgetStateProperty.all(
        // const BorderSide(color: Colors.blue),
        const BorderSide(color: AppColors.primaryColor),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(vertical: 18),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );

  static final ElevatedButtonThemeData darkElevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all(0),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.lightTextSubtle; // Disabled text color in dark mode
          }
          // return Colors.white; // Default text color
          return AppColors.onPrimary; // Default text color
        },
      ),
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return Colors
                .grey.shade800; // Disabled background color in dark mode
          }
          // return Colors.blueGrey; // Default dark background color
          return AppColors.primaryColor; // Default dark background color
        },
      ),
      side: WidgetStateProperty.all(
        // const BorderSide(color: Colors.blueGrey),
        const BorderSide(color: AppColors.primaryColor),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(vertical: 18),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}
